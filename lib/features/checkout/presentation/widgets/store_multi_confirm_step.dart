part of 'store_multi_order_steps.dart';

class _StepChip extends StatelessWidget {
  const _StepChip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xEDFFFFFF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
          color: AppColors.black,
        ),
      ),
    );
  }
}

/// Figma 40px translucent back button used over route maps.
class _MapBack extends StatelessWidget {
  const _MapBack({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Directionality.of(context) == TextDirection.rtl
          ? Transform.flip(
              flipX: true,
              child: SvgPicture.asset(
                'assets/figma/back_40.svg',
                width: 40,
                height: 40,
              ),
            )
          : SvgPicture.asset('assets/figma/back_40.svg', width: 40, height: 40),
    );
  }
}

/// Figma order heading: 32px package icon + "Order #n" 24 w500.
class _OrderHeading extends StatelessWidget {
  const _OrderHeading({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: Center(
            child: SvgPicture.asset(
              'assets/figma/order_package.svg',
              width: 28,
              height: 27.28,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          context.l10n.orderNumber(index + 1),
          style: const TextStyle(
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }
}

/// Figma screen 6 — confirm all multi-order routes + tip.
class StoreMultiConfirmRouteStep extends ConsumerWidget {
  const StoreMultiConfirmRouteStep({
    super.key,
    required this.serviceId,
    required this.onBack,
    required this.onEditOrder,
  });

  final int serviceId;
  final VoidCallback onBack;
  final ValueChanged<int> onEditOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final price = ref.watch(draftPriceProvider(serviceId));
    final notifier = ref.read(orderDraftProvider(serviceId).notifier);
    final kind = ServiceKind.fromId(serviceId);
    final totalSteps = draft.stops.length + 2;
    final legKm = price.distanceKm / draft.stops.length;
    final legFee = price.deliveryFee / draft.stops.length;

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 288,
          child: MapCanvas(
            pickup: _point(draft.firstPickup),
            dropoff: _point(draft.lastDropoff),
            height: 288,
            radius: 0,
            simplified: true,
          ),
        ),
        Positioned.fill(
          top: 264,
          child: Material(
            color: AppColors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              side: BorderSide(color: Color(0xFFE5E7E2)),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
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
                const SizedBox(height: 16),
                Text(
                  l10n.confirmYourRoute,
                  style: const TextStyle(
                    fontSize: 22,
                    height: 27 / 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${kind.title(l10n)} · ${l10n.checkBothLocations}',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 20 / 13,
                    color: Color(0xFF737373),
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < draft.stops.length; i++) ...[
                  _OrderRouteCard(
                    index: i,
                    stop: draft.stops[i],
                    distanceLabel: l10n.distanceKm(Formatters.km(legKm)),
                    feeLabel: context.money(legFee),
                    eta: l10n.estimatedDeliveryWindow(
                      '${price.estimatedDeliveryMinutes}',
                    ),
                    onEdit: () => onEditOrder(i),
                  ),
                  const SizedBox(height: 24),
                ],
                CheckoutTipCard(
                  selectedTip: draft.tip,
                  onSelect: (tip) =>
                      notifier.update((d) => d.copyWith(tip: tip)),
                  onCustom: () => _customTip(context, ref),
                ),
                const SizedBox(height: 16),
                // How much the driver collects from each customer (optional).
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7E2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.collectGoodsTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.goodsAmountHint,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF737373),
                        ),
                      ),
                      for (final (i, s) in draft.stops.indexed) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                s.legReceiverName.trim().isNotEmpty
                                    ? '${i + 1}. ${s.legReceiverName.trim()}'
                                    : l10n.orderNumber(i + 1),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 130,
                              child: TextFormField(
                                key: ValueKey('collect-$i'),
                                initialValue: s.collectAmount == null
                                    ? ''
                                    : s.collectAmount!.toStringAsFixed(0),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: '0',
                                  suffixText: l10n.currencyAed,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onChanged: (v) {
                                  final amount = double.tryParse(v.trim());
                                  final stop = ref
                                      .read(orderDraftProvider(serviceId))
                                      .stops[i];
                                  notifier.setStop(
                                    i,
                                    amount == null || amount <= 0
                                        ? stop.copyWith(
                                            clearCollectAmount: true,
                                          )
                                        : stop.copyWith(collectAmount: amount),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7E2)),
                  ),
                  child: const SavedCardPicker(),
                ),
              ],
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
                  _MapBack(onTap: onBack),
                  const SizedBox(width: 16),
                  _StepChip(
                    text: l10n.routeStepOf(draft.stops.length, totalSteps),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _customTip(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final draft = ref.read(orderDraftProvider(serviceId));
    final notifier = ref.read(orderDraftProvider(serviceId).notifier);
    final controller = TextEditingController(
      text: draft.tip > 0 ? draft.tip.toStringAsFixed(0) : '',
    );
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.tipCustom),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          cursorColor: AppColors.primary,
          style: AppTextStyles.input,
          decoration: InputDecoration(prefixText: tr('AED ')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              ctx,
              double.tryParse(controller.text.trim()) ?? 0,
            ),
            child: Text(l10n.apply),
          ),
        ],
      ),
    );
    if (value != null) {
      notifier.update((d) => d.copyWith(tip: value));
    }
  }
}

class _OrderRouteCard extends StatelessWidget {
  const _OrderRouteCard({
    required this.index,
    required this.stop,
    required this.distanceLabel,
    required this.feeLabel,
    required this.eta,
    required this.onEdit,
  });

  final int index;
  final StopDraft stop;
  final String distanceLabel;
  final String feeLabel;
  final String eta;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const border = Color(0xFFE5E7E2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _OrderHeading(index: index),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              _AddrRow(
                marker: 'assets/figma/marker_pickup.svg',
                label: l10n.pickupCaps,
                value: stop.pickup?.fullAddress ?? '—',
                onEdit: onEdit,
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: border),
              const SizedBox(height: 12),
              _AddrRow(
                marker: 'assets/figma/marker_dropoff.svg',
                label: l10n.dropoffCaps,
                value: stop.dropoff?.fullAddress ?? '—',
                onEdit: onEdit,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5FAEE),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        distanceLabel,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.routeDistance,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF898989),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        feeLabel,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF245501),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.deliveryFee,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF898989),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                eta,
                style: const TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  color: Color(0xFF737373),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
