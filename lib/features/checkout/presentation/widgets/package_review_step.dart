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
  Future<void> _promoSheet() async {
    final l10n = context.l10n;
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final controller = TextEditingController(text: draft.promoCode ?? '');
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(ctx).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.applyPromoCode,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: controller,
              hint: l10n.promoCode,
              autofocus: true,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                child: Text(l10n.apply),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || code == null) return;
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    if (code.isEmpty) {
      notifier.update((d) => d.copyWith(clearPromo: true));
    } else if (PricingRules.isValidPromo(code)) {
      notifier.update((d) => d.copyWith(promoCode: code.toUpperCase()));
      context.showSnackBar(l10n.promoApplied);
    } else {
      notifier.update((d) => d.copyWith(clearPromo: true));
      context.showSnackBar(l10n.promoInvalid, isError: true);
    }
  }

  Future<void> _customTip() async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.tipCustom),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(hintText: l10n.tipLabel),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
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
      ref
          .read(orderDraftProvider(widget.serviceId).notifier)
          .update((d) => d.copyWith(tip: value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final price = ref.watch(draftPriceProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final top = MediaQuery.paddingOf(context).top;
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

    Widget header(String title, VoidCallback onEdit) => Row(
          children: [
            Expanded(child: Text(title, style: sectionTitle)),
            InkWell(
              onTap: onEdit,
              child: Text(
                l10n.edit,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        );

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
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.grey200),
    );

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primarySoft,
                AppColors.primarySoft.withValues(alpha: 0.3),
              ],
            ),
          ),
          padding: EdgeInsets.fromLTRB(16, top + 8, 16, 14),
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
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.readyToSend,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 26,
                  color: AppColors.grey900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.reviewDeliveryHint,
                style: const TextStyle(color: AppColors.grey600, fontSize: 13),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              // Summary: locations, package, time & payment, total fee.
              Container(
                padding: const EdgeInsets.all(14),
                decoration: cardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    header(l10n.locationsAndContacts, widget.onEditLocations),
                    const SizedBox(height: 10),
                    _LocRow(
                      label: l10n.pickupLocation.toUpperCase(),
                      address: draft.firstPickup?.fullAddress ?? '—',
                      contact: contact(draft.senderName, draft.senderPhone),
                      dotAsset: AssetPaths.iconPickupDot,
                    ),
                    const SizedBox(height: 12),
                    _LocRow(
                      label: l10n.dropoffLocation.toUpperCase(),
                      address: draft.lastDropoff?.fullAddress ?? '—',
                      contact: contact(draft.receiverName, draft.receiverPhone),
                      dotAsset: AssetPaths.iconDropoffDot,
                    ),
                    const Divider(height: 26),
                    header(l10n.stepPackage, widget.onEditPackage),
                    const SizedBox(height: 6),
                    Text(
                      details.isEmpty ? size : '$size · $details',
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (draft.notes.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(draft.notes.trim(), style: grey),
                    ],
                    const Divider(height: 26),
                    header(l10n.timeAndPayment, widget.onEditDelivery),
                    const SizedBox(height: 6),
                    Text(
                      '${isRush ? l10n.rushInMinutes : l10n.standard} · ${l10n.pickupInMinutes}',
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isRush
                          ? '${l10n.distanceKm(Formatters.km(price.distanceKm))} · ${l10n.deliveryAfterPickup('${price.estimatedDeliveryMinutes}')}'
                          : '${l10n.distanceKm(Formatters.km(price.distanceKm))} · ${l10n.standardTimeNote}',
                      style: grey,
                    ),
                    const SizedBox(height: 4),
                    Text(payLine, style: grey),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          if (price.minOrderFee > 0)
                            _CostLine(
                              label: l10n.minOrderFeeLabel,
                              value: context.money(price.minOrderFee),
                            ),
                          if (price.rushFee > 0)
                            _CostLine(
                              label: l10n.rushFeeLabel,
                              value: context.money(price.rushFee),
                            ),
                          _CostLine(
                            label: l10n.distanceCharge(
                              context.money(price.perKmRate),
                              Formatters.km(price.distanceKm),
                            ),
                            value: context.money(price.distanceFee),
                          ),
                          if (price.vehicleFee > 0)
                            _CostLine(
                              label: l10n.vehicleSurcharge,
                              value: context.money(price.vehicleFee),
                            ),
                          _CostLine(
                            label: l10n.appCommissionFixed(
                              context.money(price.appCommission),
                            ),
                            value: context.money(price.appCommission),
                          ),
                          const Divider(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.totalDeliveryFee,
                                      style: context.textTheme.bodyMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      receiverCash
                                          ? l10n.payReceiverCashLine
                                          : senderCash
                                              ? l10n.paySenderCashLine
                                              : l10n.cardPaymentReview,
                                      style: grey?.copyWith(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                context.money(price.total),
                                style: context.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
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
          ),
        ),
      ],
    );
  }
}
