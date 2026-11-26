import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/map_canvas.dart';
import '../../../../shared/widgets/primary_button.dart';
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

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _address = TextEditingController(text: e?.address ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _label = e?.label ?? AddressLabel.home;
    _lat = e?.latitude ?? PlacesCatalog.currentLocation.latitude;
    _lng = e?.longitude ?? PlacesCatalog.currentLocation.longitude;
  }

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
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
            MapCanvas(height: 160, pickup: MapPoint(_lat, _lng)),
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
