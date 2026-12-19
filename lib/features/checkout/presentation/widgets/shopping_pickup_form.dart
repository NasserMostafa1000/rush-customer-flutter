part of 'shopping_flow_steps.dart';

class _ShoppingPickupStepState extends ConsumerState<ShoppingPickupStep> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    _name = TextEditingController(text: draft.senderName);
    _phone = TextEditingController(text: draft.senderPhone);
    _notes = TextEditingController(text: draft.stops.first.pickupNotes);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// Map pick with home / work, building and apartment or office number.
  /// [preset] comes from a saved Home / Work row.
  Future<void> _pickLocation([Place? preset]) async {
    final current =
        ref.read(orderDraftProvider(widget.serviceId)).stops.first.pickup;
    final initial = preset == null
        ? current
        : preset.latitude != 0
            ? preset
            : current;
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(
        title: context.l10n.pickupLocation,
        initial: initial,
        askPlaceType: true,
        placeType: preset?.placeType,
      ),
    );
    if (place == null || !mounted) return;
    ref.read(orderDraftProvider(widget.serviceId).notifier).setPickup(0, place);
  }

  /// Field / map tap: choose one of the saved addresses, or a new place on
  /// the map. A saved address already has lat/lng, building and flat.
  Future<void> _choosePickup() async {
    final saved = ref.read(addressesProvider).valueOrNull ?? const [];
    if (saved.isEmpty) return _pickLocation();
    final l10n = context.l10n;
    final choice = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.6,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(
                l10n.savedAddresses,
                style: ctx.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (final a in saved)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    switch (a.label) {
                      AddressLabel.home => Icons.home_outlined,
                      AddressLabel.work => Icons.work_outline_rounded,
                      AddressLabel.other => Icons.location_on_outlined,
                    },
                    color: AppColors.primary,
                  ),
                  title: Text(
                    a.toPlace().fullAddress,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => Navigator.pop(ctx, a),
                ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.add_location_alt_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  l10n.pickOnMap,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                onTap: () => Navigator.pop(ctx, 'map'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice is SavedAddress) {
      ref
          .read(orderDraftProvider(widget.serviceId).notifier)
          .setPickup(0, choice.toPlace());
    } else {
      await _pickLocation();
    }
  }

  /// Home / Work row: a saved one is used as is; otherwise pick on the map.
  void _onSavedRow(Place p) {
    if (p.latitude != 0) {
      ref.read(orderDraftProvider(widget.serviceId).notifier).setPickup(0, p);
    } else {
      _pickLocation(p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final pickup = draft.stops.first.pickup;
    final top = MediaQuery.paddingOf(context).top;

    return Form(
      key: widget.formKey,
      child: Column(
        children: [
          Expanded(
            flex: 30,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _choosePickup,
                        child: MapCanvas(
                          height: constraints.maxHeight,
                          radius: 0,
                          pickup: pickup == null
                              ? null
                              : MapPoint(pickup.latitude, pickup.longitude),
                          simplified: true,
                        ),
                      ),
                    ),
                    if (pickup != null)
                      Align(
                        alignment: const Alignment(0, -0.1),
                        child: _MapPinLabel(label: tr('Pickup')),
                      ),
                    Positioned(
                      top: top + 8,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: [
                          _RoundBack(onTap: widget.onBack),
                          const Spacer(),
                          _StepPill(text: '1 of 7 · ${l10n.stepRoute}'),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Expanded(
            flex: 70,
            child: Material(
              color: AppColors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              clipBehavior: Clip.antiAlias,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  Center(
                    child: SvgPicture.asset('assets/figma/sheet_handle.svg',
                        width: 60, height: 3),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/figma/location.svg',
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.pickupLocation,
                        style: const TextStyle(
                          color: AppColors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    key: ValueKey('pickup-${pickup?.fullAddress ?? 'empty'}'),
                    readOnly: true,
                    required: true,
                    hint: l10n.enterPickupLocation,
                    initialValue: pickup?.fullAddress,
                    onTap: _choosePickup,
                    suffix: const Icon(
                      Icons.map_outlined,
                      color: AppColors.primary,
                    ),
                    validator: (_) =>
                        pickup == null ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 10),
                  _SavedPlacesList(onPick: _onSavedRow),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.pickupNotesOptional,
                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        '${_notes.text.characters.length} / 200',
                        style: const TextStyle(
                          color: Color(0xFF737373),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _notes,
                    hint: l10n.notesHint,
                    maxLines: 3,
                    maxLength: 200,
                    counterText: '',
                    onChanged: (v) {
                      setState(() {});
                      notifier.setStop(
                        0,
                        draft.stops.first.copyWith(pickupNotes: v),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.senderLabel,
                    style: const TextStyle(
                      color: AppColors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.fullNameRequired,
                    style: const TextStyle(
                      color: AppColors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 16 / 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _name,
                    required: true,
                    hint: l10n.fullName,
                    onChanged: (v) =>
                        notifier.update((d) => d.copyWith(senderName: v)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.mobileNumberRequired,
                    style: const TextStyle(
                      color: AppColors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 16 / 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _UaePhoneRow(
                    controller: _phone,
                    onChanged: (v) =>
                        notifier.update((d) => d.copyWith(senderPhone: v)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma screen 5 — map + drop-off + notes + receiver.
class ShoppingDropoffStep extends ConsumerStatefulWidget {
  const ShoppingDropoffStep({
    super.key,
    required this.serviceId,
    required this.formKey,
    required this.onBack,
  });

  final int serviceId;
  final GlobalKey<FormState> formKey;
  final VoidCallback onBack;

  @override
  ConsumerState<ShoppingDropoffStep> createState() =>
      _ShoppingDropoffStepState();
}
