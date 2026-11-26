import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/interactive_location_map.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/datasources/device_location_service.dart';
import '../../data/datasources/places_catalog.dart';
import '../../domain/entities/saved_address.dart';
import '../providers/addresses_providers.dart';

/// Arguments for [LocationPickerPage] (passed via `GoRouter.extra`).
class LocationPickerArgs {
  const LocationPickerArgs({required this.title, this.initial});

  final String title;
  final Place? initial;
}

/// Location picker: map drag · search · current GPS · manual address ·
/// building name · apartment number.
class LocationPickerPage extends ConsumerStatefulWidget {
  const LocationPickerPage({super.key, required this.args});

  final LocationPickerArgs args;

  @override
  ConsumerState<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends ConsumerState<LocationPickerPage> {
  static const _location = DeviceLocationService();

  final _search = TextEditingController();
  final _address = TextEditingController();
  final _building = TextEditingController();
  final _apartment = TextEditingController();
  final _searchFocus = FocusNode();

  late double _lat;
  late double _lng;
  bool _locating = false;
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.args.initial ?? PlacesCatalog.currentLocation;
    _lat = initial.latitude;
    _lng = initial.longitude;
    _search.text = initial.name;
    _address.text = initial.address;
    _building.text = initial.buildingName;
    _apartment.text = initial.apartmentNumber;
    _searchFocus.addListener(() {
      if (_searchFocus.hasFocus) {
        setState(() => _showResults = true);
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _address.dispose();
    _building.dispose();
    _apartment.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Place _composePlace({
    required String name,
    required String address,
    required double lat,
    required double lng,
  }) {
    return Place(
      name: name,
      address: address,
      latitude: lat,
      longitude: lng,
      buildingName: _building.text.trim(),
      apartmentNumber: _apartment.text.trim(),
    );
  }

  void _applyPlace(Place place) {
    setState(() {
      _lat = place.latitude;
      _lng = place.longitude;
      _search.text = place.name;
      _address.text = place.address;
      if (place.buildingName.isNotEmpty) {
        _building.text = place.buildingName;
      }
      if (place.apartmentNumber.isNotEmpty) {
        _apartment.text = place.apartmentNumber;
      }
      _showResults = false;
    });
    _searchFocus.unfocus();
  }

  void _onMapMoved(double lat, double lng) {
    _lat = lat;
    _lng = lng;
  }

  void _syncFromMap() {
    final place = PlacesCatalog.placeFromCoordinates(
      _lat,
      _lng,
      pinnedLabel: context.l10n.pinnedLocation,
    );
    setState(() {
      if (!_searchFocus.hasFocus) {
        _search.text = place.name;
      }
      _address.text = place.address;
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    final result = await _location.resolveCurrent(
      currentLocationLabel: context.l10n.currentLocation,
    );
    if (!mounted) return;
    setState(() => _locating = false);
    if (!result.fromGps) {
      context.showSnackBar(
        context.l10n.locationPermissionDenied,
        isError: true,
      );
    }
    _applyPlace(
      Place(
        name: context.l10n.currentLocation,
        address: result.place.address,
        latitude: result.place.latitude,
        longitude: result.place.longitude,
        buildingName: _building.text.trim(),
        apartmentNumber: _apartment.text.trim(),
      ),
    );
  }

  void _confirm() {
    final address = _address.text.trim();
    if (address.isEmpty) {
      context.showSnackBar(context.l10n.addressRequired, isError: true);
      return;
    }
    final place = _composePlace(
      name: _search.text.trim().isEmpty ? address : _search.text.trim(),
      address: address,
      lat: _lat,
      lng: _lng,
    );
    context.pop(place);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    // Fixed sheet height keeps address / building / apartment always visible.
    final sheetHeight =
        (media.size.height * 0.52).clamp(320.0, 460.0) + (keyboard > 0 ? 0 : 0);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF3E4),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: InteractiveLocationMap(
              latitude: _lat,
              longitude: _lng,
              onMoved: _onMapMoved,
              onMoveEnd: _syncFromMap,
            ),
          ),
          SafeArea(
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
                            decoration: InputDecoration(
                              hintText: l10n.searchOrPickOnMap,
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _search.text.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _search.clear();
                                        setState(() {});
                                      },
                                    ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 14,
                              ),
                            ),
                            onChanged: (_) =>
                                setState(() => _showResults = true),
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
          Positioned(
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
          Positioned(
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
                              Text(
                                widget.args.title,
                                style: context.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.locationPickerHint,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: AppColors.grey500,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                l10n.addressLine,
                                style: context.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _address,
                                maxLines: 3,
                                minLines: 2,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  hintText: l10n.enterAddressManually,
                                  filled: true,
                                  fillColor: const Color(0xFFF7F8F4),
                                  prefixIcon: const Icon(
                                    Icons.edit_location_alt_outlined,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: AppColors.grey300,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: AppColors.grey300,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: AppColors.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _building,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                        labelText: l10n.buildingName,
                                        filled: true,
                                        fillColor: const Color(0xFFF7F8F4),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: _apartment,
                                      textInputAction: TextInputAction.done,
                                      decoration: InputDecoration(
                                        labelText: l10n.apartmentNumber,
                                        filled: true,
                                        fillColor: const Color(0xFFF7F8F4),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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

class _SearchResultsPanel extends ConsumerWidget {
  const _SearchResultsPanel({
    required this.query,
    required this.onCurrentLocation,
    required this.onPlace,
    required this.onUseTypedAddress,
  });

  final String query;
  final VoidCallback onCurrentLocation;
  final ValueChanged<Place> onPlace;
  final VoidCallback onUseTypedAddress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saved =
        ref.watch(addressesProvider).asData?.value ?? const <SavedAddress>[];
    final results = PlacesCatalog.search(query);

    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(16),
      color: AppColors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 280),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            ListTile(
              leading: const Icon(
                Icons.my_location_rounded,
                color: AppColors.primary,
              ),
              title: Text(l10n.useCurrentLocation),
              onTap: onCurrentLocation,
            ),
            if (query.isNotEmpty)
              ListTile(
                leading: const Icon(
                  Icons.edit_location_alt_outlined,
                  color: AppColors.primary,
                ),
                title: Text(l10n.useTypedAddress),
                subtitle: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: onUseTypedAddress,
              ),
            if (query.isEmpty && saved.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Text(l10n.savedPlaces, style: context.textTheme.labelLarge),
              ),
              for (final a in saved)
                ListTile(
                  leading: Icon(
                    switch (a.label) {
                      AddressLabel.home => Icons.home_rounded,
                      AddressLabel.work => Icons.work_rounded,
                      AddressLabel.other => Icons.place_rounded,
                    },
                    color: AppColors.primary,
                  ),
                  title: Text(
                    switch (a.label) {
                      AddressLabel.home => l10n.labelHome,
                      AddressLabel.work => l10n.labelWork,
                      AddressLabel.other => l10n.labelOther,
                    },
                  ),
                  subtitle: Text(
                    a.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onPlace(a.toPlace()),
                ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                query.isEmpty ? l10n.nearbyPlaces : l10n.searchPlaces,
                style: context.textTheme.labelLarge,
              ),
            ),
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(l10n.noResults, textAlign: TextAlign.center),
              )
            else
              for (final p in results)
                ListTile(
                  leading: const Icon(
                    Icons.place_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(p.name),
                  subtitle: Text(
                    p.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onPlace(p),
                ),
          ],
        ),
      ),
    );
  }
}
