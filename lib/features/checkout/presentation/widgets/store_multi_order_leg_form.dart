part of 'store_multi_order_steps.dart';

class _StoreMultiOrderLegStepState
    extends ConsumerState<StoreMultiOrderLegStep> {
  late final TextEditingController _details;
  late final TextEditingController _name;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final stop =
        ref.read(orderDraftProvider(widget.serviceId)).stops[widget.orderIndex];
    _details = TextEditingController(text: stop.details);
    _name = TextEditingController(text: stop.legReceiverName);
    _phone = TextEditingController(
      text: UaeMobileInputFormatter.localDigits(stop.legReceiverPhone),
    );
  }

  @override
  void dispose() {
    _details.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  StopDraft get _stop =>
      ref.read(orderDraftProvider(widget.serviceId)).stops[widget.orderIndex];

  Future<void> _pickCustomerLocation() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final stop = draft.stops[widget.orderIndex];
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(
        title: context.l10n.dropoffLocation,
        initial: stop.dropoff,
      ),
    );
    if (place == null || !mounted) return;
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    notifier.setDropoff(widget.orderIndex, place);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final stop = draft.stops[widget.orderIndex];
    final totalSteps = draft.stops.length + 2;
    final stepNo = widget.orderIndex + 1;
    // Multi orders (send and receive): one shared pickup where all orders
    // are collected, then one drop-off per customer.
    final customerPlace = stop.dropoff;

    Widget placeField(
      String label,
      String hint,
      Place? place,
      VoidCallback onTap,
    ) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  'assets/figma/location_pin.svg',
                  width: 14.83,
                  height: 18.17,
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                width: double.infinity,
                alignment: AlignmentDirectional.centerStart,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: const Color(0xFFE5E7E2), width: 1.5),
                ),
                child: Text(
                  place?.fullAddress ?? hint,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: place == null
                        ? const Color(0xFF898989)
                        : AppColors.black,
                  ),
                ),
              ),
            ),
          ],
        );

    return Column(
      children: [
        Expanded(
          flex: 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pickCustomerLocation,
                  child: MapCanvas(
                    pickup: _point(stop.pickup),
                    dropoff: _point(stop.dropoff),
                    height: double.infinity,
                    radius: 0,
                    simplified: true,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                    child: Row(
                      children: [
                        _MapBack(onTap: widget.onBack),
                        const SizedBox(width: 16),
                        _StepChip(text: l10n.routeStepOf(stepNo, totalSteps)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 6,
          child: Material(
            color: AppColors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              side: BorderSide(color: Color(0xFFE5E7E2)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Form(
              key: widget.formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(19, 15, 19, 20),
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 3,
                      decoration: BoxDecoration(
                        color: const Color(0xFFA4A4A4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _OrderHeading(index: widget.orderIndex),
                  const SizedBox(height: 24),
                  placeField(
                    l10n.dropoffLocation,
                    l10n.enterDropoffLocation,
                    customerPlace,
                    _pickCustomerLocation,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.whatsInsideRequired,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _details,
                    maxLines: 3,
                    hint: tr('Type...'),
                    onChanged: (v) => notifier.setStop(
                      widget.orderIndex,
                      _stop.copyWith(details: v),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.fieldRequired
                        : null,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/figma/receiver_fulfil.svg',
                            width: 18,
                            height: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.receiverLabel,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.fullNameRequired,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 16 / 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _name,
                    onChanged: (v) => notifier.setStop(
                      widget.orderIndex,
                      _stop.copyWith(legReceiverName: v),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.fieldRequired
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.mobileNumberRequired,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 16 / 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    hint: '5X XXX XXXX',
                    prefixText: '+971',
                    inputFormatters: const [UaeMobileInputFormatter()],
                    onChanged: (v) => notifier.setStop(
                      widget.orderIndex,
                      _stop.copyWith(legReceiverPhone: v),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.fieldRequired;
                      }
                      if (!Formatters.isValidUaeMobile(v)) {
                        return l10n.invalidPhone;
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
