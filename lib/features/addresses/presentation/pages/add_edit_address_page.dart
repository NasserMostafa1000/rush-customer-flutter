import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/interactive_location_map.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/datasources/device_location_service.dart';
import '../../data/datasources/google_places_service.dart';
import '../../data/datasources/places_catalog.dart';
import '../../domain/entities/saved_address.dart';
import '../providers/addresses_providers.dart';
import 'addresses_page.dart';
import 'location_picker_page.dart';

/// Create or edit a saved address ([existing] == null → create).
class AddEditAddressPage extends ConsumerStatefulWidget {
  const AddEditAddressPage({super.key, this.existing});

  final SavedAddress? existing;

  @override
  ConsumerState<AddEditAddressPage> createState() => _AddEditAddressPageState();
}

class _AddEditAddressPageState extends ConsumerState<AddEditAddressPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _address;
  late final TextEditingController _notes;
  late AddressLabel _label;
  late double _lat;
  late double _lng;
  bool _saving = false;
  bool _locating = false;
  bool _mapMovedByUser = false;
  int _geocodeId = 0;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _address = TextEditingController(text: e?.address ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _label = e?.label ?? AddressLabel.home;
    _lat = e?.latitude ?? PlacesCatalog.currentLocation.latitude;
    _lng = e?.longitude ?? PlacesCatalog.currentLocation.longitude;
    // A new address starts at where the user really is.
    if (e == null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _useCurrentLocation());
    }
  }

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  String get _lang => Localizations.localeOf(context).languageCode;

  void _onMapMoved(double lat, double lng) {
    _mapMovedByUser = true;
    _lat = lat;
    _lng = lng;
  }

  Future<void> _onMapIdle() async {
    if (!_mapMovedByUser) return;
    _mapMovedByUser = false;
    await _fillAddress(_lat, _lng);
  }

  Future<void> _fillAddress(double lat, double lng) async {
    final id = ++_geocodeId;
    final place = await GooglePlacesService.instance
        .reverseGeocode(lat, lng, languageCode: _lang);
    if (!mounted || id != _geocodeId || place == null) return;
    setState(() => _address.text = place.address);
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    final result = await const DeviceLocationService().resolveCurrent(
      currentLocationLabel: context.l10n.currentLocation,
    );
    if (!mounted) return;
    setState(() => _locating = false);
    if (!result.fromGps) {
      context.showSnackBar(
        context.l10n.locationPermissionDenied,
        isError: true,
      );
      return;
    }
    setState(() {
      _lat = result.place.latitude;
      _lng = result.place.longitude;
    });
    await _fillAddress(_lat, _lng);
  }

  Future<void> _pickOnMap() async {
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(title: context.l10n.addressLine),
    );
    if (place == null) return;
    setState(() {
      _address.text = place.address;
      _lat = place.latitude;
      _lng = place.longitude;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    setState(() => _saving = true);
    final notes = _notes.text.trim();
    final address = SavedAddress(
      id: widget.existing?.id ?? 0,
      label: _label,
      address: _address.text.trim(),
      latitude: _lat,
      longitude: _lng,
      notes: notes.isEmpty ? null : notes,
    );
    try {
      await ref
          .read(addressesProvider.notifier)
          .save(address, isNew: widget.existing == null);
      if (!mounted) return;
      context
        ..showSnackBar(l10n.addressSaved)
        ..pop();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      context.showSnackBar(e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String labelText(AddressLabel l) => switch (l) {
          AddressLabel.home => l10n.labelHome,
          AddressLabel.work => l10n.labelWork,
          AddressLabel.other => l10n.labelOther,
        };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? l10n.addAddress : l10n.editAddress,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 260,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: InteractiveLocationMap(
                        latitude: _lat,
                        longitude: _lng,
                        onMoved: _onMapMoved,
                        onMoveEnd: _onMapIdle,
                        embedded: true,
                      ),
                    ),
                    PositionedDirectional(
                      end: 12,
                      bottom: 12,
                      child: Material(
                        color: AppColors.white,
                        shape: const CircleBorder(),
                        elevation: 3,
                        child: IconButton(
                          onPressed: _locating ? null : _useCurrentLocation,
                          icon: _locating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(
                                  Icons.my_location_rounded,
                                  color: AppColors.primary,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              children: [
                for (final l in AddressLabel.values)
                  ChoiceChip(
                    avatar: Icon(l.icon, size: 18),
                    label: Text(labelText(l)),
                    selected: _label == l,
                    onSelected: (_) => setState(() => _label = l),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _address,
              label: l10n.addressLine,
              required: true,
              maxLines: 2,
              suffix: IconButton(
                onPressed: _pickOnMap,
                icon: const Icon(Icons.map_outlined),
                tooltip: l10n.searchPlaces,
              ),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notes,
              label: '${l10n.addressNotes} ${l10n.optional}',
              maxLines: 2,
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: l10n.save,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
