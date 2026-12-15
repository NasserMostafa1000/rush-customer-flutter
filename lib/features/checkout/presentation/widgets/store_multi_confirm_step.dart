part of 'store_multi_order_steps.dart';

class _StepChip extends StatelessWidget {
  const _StepChip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.08),
            blurRadius: 8,
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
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

    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MapCanvas(
                pickup: _point(draft.firstPickup),
                dropoff: _point(draft.lastDropoff),
                height: double.infinity,
                radius: 0,
                simplified: true,
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      CheckoutRoundIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: onBack,
                      ),
                      const SizedBox(width: 10),
                      _StepChip(
                        text: l10n.routeStepOf(draft.stops.length, totalSteps),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 7,
          child: Material(
            color: const Color(0xFFF7F7F5),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(
                  l10n.confirmYourRoute,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${kind.title(l10n)} · ${l10n.checkBothLocations}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 14),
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
                  const SizedBox(height: 12),
                ],
                // How much the driver collects from each customer (optional).
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.collectGoodsTitle,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.goodsAmountHint,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.grey500,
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
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: const SavedCardPicker(),
                ),
                const SizedBox(height: 12),
                CheckoutTipCard(
                  selectedTip: draft.tip,
                  onSelect: (tip) =>
                      notifier.update((d) => d.copyWith(tip: tip)),
                  onCustom: () async {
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
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                l10n.orderNumber(index + 1),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _AddrRow(
            label: l10n.pickupLocation,
            value: stop.pickup?.fullAddress ?? '—',
            onEdit: onEdit,
          ),
          const SizedBox(height: 8),
          _AddrRow(
            label: l10n.dropoffLocation,
            value: stop.dropoff?.fullAddress ?? '—',
            onEdit: onEdit,
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      distanceLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      feeLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  eta,
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.grey600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
