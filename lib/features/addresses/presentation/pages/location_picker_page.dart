import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/interactive_location_map.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/datasources/device_location_service.dart';
import '../../data/datasources/google_places_service.dart';
import '../../data/datasources/places_catalog.dart';
import '../../domain/entities/saved_address.dart';
import '../providers/addresses_providers.dart';

part 'location_picker_logic.dart';
part 'search_results_panel.dart';

/// Arguments for [LocationPickerPage] (passed via `GoRouter.extra`).
class LocationPickerArgs {
  const LocationPickerArgs({
    required this.title,
    this.initial,
    this.askPlaceType = false,
    this.placeType,
  });

  final String title;
  final Place? initial;

  /// Order pickup / drop-off: ask home or work; work shows office number.
  final bool askPlaceType;

  /// Home / work preselected (e.g. the saved Work row was tapped).
  final String? placeType;
}

/// Location picker: map drag · search · current GPS · manual address ·
/// building name · apartment number.
class LocationPickerPage extends ConsumerStatefulWidget {
  const LocationPickerPage({super.key, required this.args});

  final LocationPickerArgs args;

  @override
  ConsumerState<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends _LocationPickerLogic {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    // While searching, the results panel owns the screen: hide the sheet.
    final searching = _searchFocus.hasFocus || _showResults;
    // Space the sheet may use without covering the search bar
    // (status bar + 8 top padding + ~56 search bar + 12 gap).
    final maxSheet = media.size.height - keyboard - media.padding.top - 76;
    final sheetHeight = (media.size.height * 0.52)
        .clamp(320.0, 460.0)
        .clamp(0.0, maxSheet < 0 ? 0.0 : maxSheet);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF3E4),
      // The sheet is lifted by `keyboard` manually below; letting the
      // Scaffold resize too would lift it twice (over the search bar).
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: InteractiveLocationMap(
              latitude: _lat,
              longitude: _lng,
              onMoved: _onMapMoved,
              onMoveEnd: _syncFromMap,
              bottomInset: sheetHeight,
            ),
          ),
          // Must be Positioned: a non-positioned child would make the Stack
          // shrink-wrap to this header (Scaffold body height is loose), which
          // collapses the map and pushes the bottom sheet off-screen.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Material(
                          color: AppColors.white,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_rounded),
                            onPressed: () => context.pop(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Material(
                            elevation: 2,
                            borderRadius: BorderRadius.circular(28),
                            color: AppColors.white,
                            child: TextField(
                              controller: _search,
                              focusNode: _searchFocus,
                              cursorColor: AppColors.primary,
                              style: AppTextStyles.input,
                              decoration: InputDecoration(
                                hintText: l10n.searchOrPickOnMap,
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: _search.text.isEmpty
                                    ? null
                                    : IconButton(
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () {
                                          _search.clear();
                                          _onSearchChanged('');
                                        },
                                      ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 14,
                                ),
                              ),
                              onChanged: _onSearchChanged,
                              textInputAction: TextInputAction.search,
                              onTap: () => setState(() => _showResults = true),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_showResults) ...[
                      const SizedBox(height: 8),
                      _SearchResultsPanel(
                        query: _search.text.trim(),
                        remote: _remote,
                        remoteLoading: _remoteLoading,
                        onSuggestion: _pickSuggestion,
                        onCurrentLocation: _useCurrentLocation,
                        onPlace: _applyPlace,
                        onUseTypedAddress: () {
                          final q = _search.text.trim();
                          if (q.isEmpty) return;
                          _applyPlace(
                            Place(
                              name: q,
                              address: q,
                              latitude: _lat,
                              longitude: _lng,
                              buildingName: _building.text.trim(),
                              apartmentNumber: _apartment.text.trim(),
                            ),
                          );
                          _address.text = q;
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (!searching && keyboard == 0)
            Positioned(
              key: const ValueKey('loc_fab'),
              right: 16,
              bottom: sheetHeight + 12 + keyboard,
              child: FloatingActionButton.small(
                heroTag: 'loc_fab',
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
                onPressed: _locating ? null : _useCurrentLocation,
                child: _locating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded),
              ),
            ),
          if (!searching)
            Positioned(
              // Keyed so the GPS button hiding with the keyboard does not
              // remount this sheet (which dropped the text field focus).
              key: const ValueKey('address_sheet'),
              left: 0,
              right: 0,
              bottom: keyboard,
              child: SizedBox(
                height: sheetHeight,
                child: Material(
                  elevation: 12,
                  color: AppColors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 10),
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.grey300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ..._addressFields(() => setState(() {})),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                          child: PrimaryButton(
                            label: l10n.confirmLocation,
                            onPressed: _confirm,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
