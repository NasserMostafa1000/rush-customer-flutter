part of 'shopping_flow_steps.dart';

/// Figma page 2 after Confirm route — Ready to send / Go to pay (card only).
class ShoppingReviewStep extends ConsumerStatefulWidget {
  const ShoppingReviewStep({
    super.key,
    required this.serviceId,
    required this.onBack,
    required this.onEditLocations,
    required this.onEditPackage,
    required this.onEditDelivery,
  });

  final int serviceId;
  final VoidCallback onBack;
  final VoidCallback onEditLocations;
  final VoidCallback onEditPackage;
  final VoidCallback onEditDelivery;

  @override
  ConsumerState<ShoppingReviewStep> createState() => _ShoppingReviewStepState();
}

class _ShoppingReviewStepState extends _ShoppingReviewLogic {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final price = ref.watch(draftPriceProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final stop = draft.stops.first;
    final top = MediaQuery.paddingOf(context).top;

    final senderContact = [
      if (draft.senderName.trim().isNotEmpty) draft.senderName.trim(),
      if (draft.senderPhone.trim().isNotEmpty)
        Formatters.uaePhone(draft.senderPhone),
    ].join(' · ');
    final receiverContact = [
      if (draft.receiverName.trim().isNotEmpty) draft.receiverName.trim(),
      if (draft.receiverPhone.trim().isNotEmpty)
        Formatters.uaePhone(draft.receiverPhone),
    ].join(' · ');

    final packageLine = [
      if (stop.storeName.trim().isNotEmpty) stop.storeName.trim(),
      if (stop.details.trim().isNotEmpty) stop.details.trim(),
    ].join(' · ');

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.primarySoft.withValues(alpha: 0.55),
          padding: EdgeInsets.fromLTRB(16, top + 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _RoundBack(onTap: widget.onBack),
                  const Spacer(),
                  const AiAssistantButton(),
                  _RoundIconBtn(
                    icon: Icons.headset_mic_outlined,
                    onTap: () => context.push(RoutePaths.support),
                  ),
                  const SizedBox(width: 8),
                  _RoundIconBtn(
                    icon: Icons.notifications_none_rounded,
                    badge: true,
                    onTap: () => context.push(RoutePaths.notifications),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '6 of 7 · ${l10n.stepReview}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.readyToSend,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  color: AppColors.grey900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.reviewDeliveryHint,
                style: const TextStyle(
                  color: AppColors.grey600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              _ReviewCard(
                title: l10n.locationsAndContacts,
                onEdit: widget.onEditLocations,
                child: Column(
                  children: [
                    _LocRow(
                      label: l10n.pickupLocation.toUpperCase(),
                      address: draft.firstPickup?.fullAddress ?? '—',
                      contact: senderContact.isEmpty ? null : senderContact,
                      dotAsset: 'assets/figma/marker_pickup.svg',
                    ),
                    const Divider(height: 22),
                    _LocRow(
                      label: l10n.dropoffLocation.toUpperCase(),
                      address: draft.lastDropoff?.fullAddress ?? '—',
                      contact: receiverContact.isEmpty ? null : receiverContact,
                      dotAsset: 'assets/figma/marker_dropoff.svg',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ReviewCard(
                title: l10n.stepDetails,
                onEdit: widget.onEditPackage,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      packageLine.isEmpty ? '—' : packageLine,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (draft.notes.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        draft.notes.trim(),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.grey500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ReviewCard(
                title: l10n.timeAndPayment,
                onEdit: widget.onEditDelivery,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.asap} · ${l10n.pickupInMinutes}',
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.distanceKm(Formatters.km(price.distanceKm))} · ${l10n.deliveryAfterPickup('${price.estimatedDeliveryMinutes}')}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.cardPaymentReview,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.grey200),
                ),
                child: Column(
                  children: [
                    if (price.orderValue > 0)
                      _CostLine(
                        label: l10n.orderValueEstimated,
                        value: context.money(price.orderValue),
                      ),
                    _CostLine(
                      label: l10n.personalShoppingServices,
                      value: context.money(price.deliveryFee),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            l10n.totalToPay,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            context.money(price.total),
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CheckoutOffersRewardsCard(
                discountLabel: l10n.totalDiscount,
                discountValue: context.money(price.discount),
                onPromoTap: _promoSheet,
                loyaltyActive: draft.useLoyalty,
                onLoyaltyTap: () => notifier.update(
                  (d) => d.copyWith(useLoyalty: !d.useLoyalty),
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
                onSelect: (tip) => notifier.update((d) => d.copyWith(tip: tip)),
                onCustom: _customTip,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
