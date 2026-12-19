part of 'shopping_flow_steps.dart';

/// Figma "Ready to send?" for Send a Package: one summary card, who pays,
/// goods value to collect, offers and tip.
class PackageReviewStep extends ConsumerStatefulWidget {
  const PackageReviewStep({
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
  ConsumerState<PackageReviewStep> createState() => _PackageReviewStepState();
}

class _PackageReviewStepState extends ConsumerState<PackageReviewStep> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final price = ref.watch(draftPriceProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final grey = context.textTheme.bodySmall?.copyWith(
      color: AppColors.grey500,
      height: 1.3,
    );
    final sectionTitle = context.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w800,
    );

    String contact(String name, String phone) => [
          if (name.trim().isNotEmpty) name.trim(),
          if (phone.trim().isNotEmpty) Formatters.uaePhone(phone),
        ].join(' · ');

    final size = switch (draft.packageSize) {
      PackageSize.small => l10n.sizeSmall,
      PackageSize.medium => l10n.sizeMedium,
      PackageSize.large => l10n.sizeLarge,
    };
    final details = draft.stops.first.details.trim();
    final receiverCash = !draft.youPay &&
        draft.payer == Payer.receiver &&
        draft.paymentMethod == PaymentMethod.cash;
    final senderCash =
        draft.youPay && draft.paymentMethod == PaymentMethod.cash;
    final payLine = receiverCash
        ? l10n.payReceiverCashLine
        : senderCash
            ? l10n.paySenderCashLine
            : l10n.cardPaymentReview;
    final isRush = draft.speed == DeliverySpeed.rush;

    Widget payOption({
      required bool selected,
      required IconData icon,
      required String title,
      String? subtitle,
      required VoidCallback onTap,
    }) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: selected ? AppColors.primarySoft : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Ink(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.grey200,
                    width: selected ? 1.4 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: context.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subtitle != null) Text(subtitle, style: grey),
                        ],
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      size: 20,
                      color: selected ? AppColors.primary : AppColors.grey400,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

    final cardDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE5E7E2)),
    );

    const muted = Color(0xFF737373);
    const line14 = TextStyle(
      color: Color(0xFF171717),
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 20 / 14,
    );
    const line12 = TextStyle(color: muted, fontSize: 12, height: 16 / 12);
    const divider = Divider(height: 1, thickness: 1, color: Color(0xFFE5E7E2));

    return FigmaStepScaffold(
      onBack: widget.onBack,
      stepLabel: '6 of 7 · ${l10n.stepReview}',
      title: l10n.readyToSend,
      subtitle: l10n.reviewDeliveryHint,
      children: [
              FigmaEditHeading(
                title: l10n.locationsAndContacts,
                editLabel: l10n.edit,
                onEdit: widget.onEditLocations,
              ),
              const SizedBox(height: 10),
              _LocRow(
                label: l10n.pickupLocation.toUpperCase(),
                address: draft.firstPickup?.fullAddress ?? '—',
                contact: contact(draft.senderName, draft.senderPhone),
                dotAsset: 'assets/figma/marker_pickup.svg',
              ),
              const SizedBox(height: 10),
              _LocRow(
                label: l10n.dropoffLocation.toUpperCase(),
                address: draft.lastDropoff?.fullAddress ?? '—',
                contact: contact(draft.receiverName, draft.receiverPhone),
                dotAsset: 'assets/figma/marker_dropoff.svg',
              ),
              const SizedBox(height: 14),
              divider,
              const SizedBox(height: 14),
              FigmaEditHeading(
                title: l10n.stepPackage,
                editLabel: l10n.edit,
                onEdit: widget.onEditPackage,
              ),
              const SizedBox(height: 6),
              Text(details.isEmpty ? size : '$size · $details', style: line14),
              if (draft.notes.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(draft.notes.trim(), style: line12),
              ],
              const SizedBox(height: 14),
              divider,
              const SizedBox(height: 14),
              FigmaEditHeading(
                title: l10n.timeAndPayment,
                editLabel: l10n.edit,
                onEdit: widget.onEditDelivery,
              ),
              const SizedBox(height: 6),
              Text(
                '${isRush ? l10n.rushInMinutes : l10n.standard} · ${l10n.pickupInMinutes}',
                style: line14,
              ),
              const SizedBox(height: 6),
              Text(
                isRush
                    ? '${l10n.distanceKm(Formatters.km(price.distanceKm))} · ${l10n.deliveryAfterPickup('${price.estimatedDeliveryMinutes}')}'
                    : '${l10n.distanceKm(Formatters.km(price.distanceKm))} · ${l10n.standardTimeNote}',
                style: line12,
              ),
              const SizedBox(height: 6),
              Text(payLine, style: line12),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5FAEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.totalDeliveryFee,
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            payLine,
                            style: const TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      context.money(price.total),
                      style: const TextStyle(
                        color: Color(0xFF245501),
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Who pays the delivery.
              Container(
                padding: const EdgeInsets.all(14),
                decoration: cardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.whoPaysDelivery, style: sectionTitle),
                    const SizedBox(height: 10),
                    payOption(
                      selected: draft.youPay &&
                          draft.paymentMethod == PaymentMethod.card,
                      icon: Icons.credit_card_rounded,
                      title: l10n.payWithCard,
                      subtitle: l10n.youPayOnlineHint,
                      onTap: () => notifier.update(
                        (d) => d.copyWith(
                          youPay: true,
                          paymentMethod: PaymentMethod.card,
                          payer: Payer.sender,
                        ),
                      ),
                    ),
                    if (draft.youPay &&
                        draft.paymentMethod == PaymentMethod.card)
                      const SavedCardPicker(),
                    payOption(
                      selected: senderCash,
                      icon: Icons.payments_outlined,
                      title: l10n.payCashToDriver,
                      onTap: () => notifier.update(
                        (d) => d.copyWith(
                          youPay: true,
                          paymentMethod: PaymentMethod.cash,
                          payer: Payer.sender,
                        ),
                      ),
                    ),
                    payOption(
                      selected: receiverCash,
                      icon: Icons.person_pin_circle_outlined,
                      title: l10n.collectFromReceiver,
                      subtitle: l10n.collectFromReceiverHint,
                      onTap: () => notifier.update(
                        (d) => d.copyWith(
                          youPay: false,
                          paymentMethod: PaymentMethod.cash,
                          payer: Payer.receiver,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Goods value the driver collects for the sender.
              Container(
                padding: const EdgeInsets.fromLTRB(14, 6, 8, 12),
                decoration: cardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppColors.primary,
                      value: draft.collectGoods,
                      onChanged: (on) => notifier.update(
                        (d) => on
                            ? d.copyWith(collectGoods: true)
                            : d.copyWith(
                                collectGoods: false,
                                clearCollectAmount: true,
                              ),
                      ),
                      title: Text(l10n.collectGoodsTitle, style: sectionTitle),
                      subtitle: Text(l10n.collectGoodsSubtitle, style: grey),
                    ),
                    if (draft.collectGoods) ...[
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: AppTextField(
                          hint: l10n.goodsAmountLabel,
                          initialValue: draft.collectAmount == null
                              ? ''
                              : draft.collectAmount!.toStringAsFixed(2),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          suffix: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(l10n.currencyAed),
                          ),
                          onChanged: (v) {
                            final amount = double.tryParse(v.trim());
                            notifier.update(
                              (d) => amount == null || amount <= 0
                                  ? d.copyWith(clearCollectAmount: true)
                                  : d.copyWith(collectAmount: amount),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(l10n.goodsAmountHint, style: grey),
                    ],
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
              CheckoutTipCard(
                selectedTip: draft.tip,
                onSelect: (tip) => notifier.update((d) => d.copyWith(tip: tip)),
                onCustom: _customTip,
              ),
      ],
    );
  }
}
