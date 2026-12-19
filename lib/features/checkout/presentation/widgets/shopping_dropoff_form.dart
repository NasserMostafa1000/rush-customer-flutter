part of 'shopping_flow_steps.dart';

class _ShoppingDropoffStepState extends ConsumerState<ShoppingDropoffStep> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    _name = TextEditingController(text: draft.receiverName);
    _phone = TextEditingController(text: draft.receiverPhone);
    _notes = TextEditingController(text: draft.stops.first.dropoffNotes);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(
        title: context.l10n.dropoffLocation,
        initial: draft.stops.first.dropoff,
        askPlaceType: true,
      ),
    );
    if (place != null) {
      ref
          .read(orderDraftProvider(widget.serviceId).notifier)
          .setDropoff(0, place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final pickup = draft.stops.first.pickup;
    final dropoff = draft.stops.first.dropoff;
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
                        onTap: _pickLocation,
                        child: MapCanvas(
                          height: constraints.maxHeight,
                          radius: 0,
                          pickup: pickup == null
                              ? null
                              : MapPoint(pickup.latitude, pickup.longitude),
                          dropoff: dropoff == null
                              ? null
                              : MapPoint(dropoff.latitude, dropoff.longitude),
                          simplified: true,
                        ),
                      ),
                    ),
                    if (pickup != null)
                      Align(
                        alignment: const Alignment(-0.35, -0.15),
                        child: _MapPinLabel(label: tr('Pickup')),
                      ),
                    if (dropoff != null)
                      Align(
                        alignment: const Alignment(0.35, 0.2),
                        child: _MapPinLabel(label: tr('Dropoff')),
                      ),
                    Positioned(
                      top: top + 8,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: [
                          _RoundBack(onTap: widget.onBack),
                          const Spacer(),
                          _StepPill(text: '2 of 7 · ${l10n.stepRoute}'),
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
                        l10n.dropoffLocation,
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
                    key: ValueKey('dropoff-${dropoff?.fullAddress ?? 'empty'}'),
                    readOnly: true,
                    required: true,
                    hint: l10n.enterDropoffLocation,
                    initialValue: dropoff?.fullAddress,
                    onTap: _pickLocation,
                    suffix: const Icon(
                      Icons.map_outlined,
                      color: AppColors.primary,
                    ),
                    validator: (_) =>
                        dropoff == null ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.dropoffNotesOptional,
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
                        draft.stops.first.copyWith(dropoffNotes: v),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.receiverLabel,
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
                        notifier.update((d) => d.copyWith(receiverName: v)),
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
                        notifier.update((d) => d.copyWith(receiverPhone: v)),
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
