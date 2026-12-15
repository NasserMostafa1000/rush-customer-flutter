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
    final isSend = draft.kind == ServiceKind.sendPackage;
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(
        title:
            isSend ? context.l10n.dropoffLocation : context.l10n.pickupLocation,
        initial: isSend ? stop.dropoff : stop.pickup,
      ),
    );
    if (place == null || !mounted) return;
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    if (isSend) {
      notifier.setDropoff(widget.orderIndex, place);
    } else {
      notifier.setPickup(widget.orderIndex, place);
    }
  }

  /// The store's own place: pickup when sending, drop-off when receiving.
  /// Shared by every order (see [OrderDraftNotifier.setPickup]).
  Future<void> _pickStoreLocation() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final stop = draft.stops[widget.orderIndex];
    final isSend = draft.kind == ServiceKind.sendPackage;
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(
        title:
            isSend ? context.l10n.pickupLocation : context.l10n.dropoffLocation,
        initial: isSend ? stop.pickup : stop.dropoff,
      ),
    );
    if (place == null || !mounted) return;
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    if (isSend) {
      notifier.setPickup(widget.orderIndex, place);
    } else {
      notifier.setDropoff(widget.orderIndex, place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final stop = draft.stops[widget.orderIndex];
    final totalSteps = draft.stops.length + 2;
    final stepNo = widget.orderIndex + 1;
    final isSend = draft.kind == ServiceKind.sendPackage;
    final customerPlace = isSend ? stop.dropoff : stop.pickup;
    final storePlace = isSend ? stop.pickup : stop.dropoff;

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
                const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  place?.fullAddress ?? hint,
                  style: TextStyle(
                    color:
                        place == null ? AppColors.grey400 : AppColors.grey900,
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
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      CheckoutRoundIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: widget.onBack,
                      ),
                      const SizedBox(width: 10),
                      _StepChip(text: l10n.routeStepOf(stepNo, totalSteps)),
                    ],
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Form(
              key: widget.formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.grey200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.orderNumber(widget.orderIndex + 1),
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // The store place is asked once (order 1) and shared by all.
                  if (widget.orderIndex == 0) ...[
                    placeField(
                      isSend ? l10n.pickupLocation : l10n.dropoffLocation,
                      isSend
                          ? l10n.enterPickupLocation
                          : l10n.enterDropoffLocation,
                      storePlace,
                      _pickStoreLocation,
                    ),
                    const SizedBox(height: 14),
                  ],
                  placeField(
                    isSend ? l10n.dropoffLocation : l10n.pickupLocation,
                    isSend
                        ? l10n.enterDropoffLocation
                        : l10n.enterPickupLocation,
                    customerPlace,
                    _pickCustomerLocation,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.whatsInsideRequired,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.handshake_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.receiverDetails,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.fullNameRequired,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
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
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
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
