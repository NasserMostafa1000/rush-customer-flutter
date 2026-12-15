part of 'details_review_steps.dart';

class _ReviewStepState extends ConsumerState<ReviewStep> {
  final _promo = TextEditingController();
  String? _promoError;

  @override
  void initState() {
    super.initState();
    _promo.text =
        ref.read(orderDraftProvider(widget.serviceId)).promoCode ?? '';
  }

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promo.text.trim();
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    if (code.isEmpty) {
      notifier.update((d) => d.copyWith(clearPromo: true));
      setState(() => _promoError = null);
      return;
    }
    if (PricingRules.isValidPromo(code)) {
      notifier.update((d) => d.copyWith(promoCode: code.toUpperCase()));
      setState(() => _promoError = null);
    } else {
      notifier.update((d) => d.copyWith(clearPromo: true));
      setState(() => _promoError = context.l10n.promoInvalid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = widget.serviceId;
    final draft = ref.watch(orderDraftProvider(id));
    final price = ref.watch(draftPriceProvider(id));
    final user = ref.watch(currentUserProvider);
    final notifier = ref.read(orderDraftProvider(id).notifier);

    final stop = draft.stops.first;
    final shoppingContact = [
      if (draft.receiverName.trim().isNotEmpty) draft.receiverName.trim(),
      if (draft.receiverPhone.trim().isNotEmpty) draft.receiverPhone.trim(),
    ].join(' · ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (draft.isShopping) ...[
          ..._shoppingReview(draft, stop, price, shoppingContact),
        ] else ...[
          RushCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(draft.kind.icon, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        draft.kind.title(l10n),
                        style: context.textTheme.titleSmall,
                      ),
                    ),
                    StatusChip(
                      label: draft.speed == DeliverySpeed.rush
                          ? l10n.rushInMinutes
                          : l10n.standard,
                      color: draft.speed == DeliverySpeed.rush
                          ? AppColors.secondaryDark
                          : AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                RouteSummary(
                  from: draft.firstPickup?.address ?? '—',
                  to: draft.lastDropoff?.address ?? '—',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        Text(
          l10n.promoCode,
          style:
              context.textTheme.titleMedium?.copyWith(color: AppColors.black),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _promo,
                textCapitalization: TextCapitalization.characters,
                cursorColor: AppColors.primary,
                style: AppTextStyles.input,
                decoration: InputDecoration(
                  hintText: l10n.enterPromo,
                  prefixIcon: const Icon(Icons.confirmation_number_outlined),
                  errorText: _promoError,
                  suffixIcon: draft.promoCode == null
                      ? null
                      : const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                        ),
                ),
                onSubmitted: (_) => _applyPromo(),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _applyPromo,
                style: FilledButton.styleFrom(minimumSize: const Size(84, 54)),
                child: Text(l10n.apply),
              ),
            ),
          ],
        ),
        if (user != null && user.loyaltyPoints > 0) ...[
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: draft.useLoyalty,
            onChanged: (v) => notifier.update((d) => d.copyWith(useLoyalty: v)),
            title: Text(
              l10n.useLoyalty(
                '${user.loyaltyPoints}',
                context.money(user.loyaltyValue),
              ),
              style: context.textTheme.bodyMedium,
            ),
            secondary:
                const Icon(Icons.redeem_rounded, color: AppColors.secondary),
          ),
        ],
        const SizedBox(height: 24),
        Text(l10n.tipRider, style: context.textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final amount in const [5.0, 10.0, 15.0])
              ChoiceChip(
                label: Text(amount.toStringAsFixed(0)),
                selected: draft.tip == amount,
                onSelected: (_) =>
                    notifier.update((d) => d.copyWith(tip: amount)),
              ),
            ChoiceChip(
              label: Text(l10n.tipCustom),
              selected: draft.tip > 0 &&
                  draft.tip != 5 &&
                  draft.tip != 10 &&
                  draft.tip != 15,
              onSelected: (_) async {
                final controller = TextEditingController(
                  text: draft.tip > 0 ? draft.tip.toStringAsFixed(0) : '',
                );
                final value = await showDialog<double>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.tipCustom),
                    content: TextField(
                      controller: controller,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      cursorColor: AppColors.primary,
                      style: AppTextStyles.input,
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
                  notifier.update((d) => d.copyWith(tip: value));
                }
              },
            ),
          ],
        ),
        if (!draft.isShopping) ...[
          const SizedBox(height: 24),
          Text(l10n.paymentLabel, style: context.textTheme.titleMedium),
          const SizedBox(height: 4),
          // "Will you pay?" on → the customer pays online. Off → online or
          // the chosen receiver pays the driver in cash.
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: draft.youPay,
            onChanged: (on) => notifier.update(
              (d) => d.copyWith(
                youPay: on,
                paymentMethod: PaymentMethod.card,
                payer: Payer.sender,
              ),
            ),
            title: Text(l10n.willYouPay),
            subtitle: Text(
              draft.youPay ? l10n.youPayOnlineHint : l10n.chooseWhoPaysHint,
            ),
          ),
          const SizedBox(height: 6),
          SelectableCard(
            compact: true,
            selected: draft.paymentMethod == PaymentMethod.card,
            onTap: () => notifier.update(
              (d) => d.copyWith(
                paymentMethod: PaymentMethod.card,
                payer: Payer.sender,
              ),
            ),
            icon: Icons.credit_card_rounded,
            title: l10n.payWithCard,
          ),
          if (draft.paymentMethod == PaymentMethod.card)
            const SavedCardPicker(),
          if (draft.youPay) ...[
            // Sender pays the driver in cash (app takes its commission).
            const SizedBox(height: 10),
            SelectableCard(
              compact: true,
              selected: draft.paymentMethod == PaymentMethod.cash,
              onTap: () => notifier.update(
                (d) => d.copyWith(
                  paymentMethod: PaymentMethod.cash,
                  payer: Payer.sender,
                ),
              ),
              icon: Icons.payments_rounded,
              title: l10n.payCashToDriver,
            ),
          ],
          if (!draft.youPay) ...[
            const SizedBox(height: 10),
            SelectableCard(
              compact: true,
              selected: draft.payer == Payer.receiver &&
                  draft.paymentMethod == PaymentMethod.cash,
              onTap: () => notifier.update(
                (d) => d.copyWith(
                  paymentMethod: PaymentMethod.cash,
                  payer: Payer.receiver,
                ),
              ),
              icon: Icons.payments_rounded,
              title: l10n.collectFromReceiver,
              subtitle: l10n.collectFromReceiverHint,
            ),
            if (draft.payer == Payer.receiver &&
                draft.paymentMethod == PaymentMethod.cash) ...[
              if (draft.stops.length > 1) ...[
                const SizedBox(height: 14),
                Text(
                  l10n.whichReceiverPays,
                  style: context.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                for (final (i, s) in draft.stops.indexed) ...[
                  SelectableCard(
                    compact: true,
                    selected: draft.collectStopIndex == i,
                    onTap: () =>
                        notifier.update((d) => d.copyWith(collectStopIndex: i)),
                    icon: Icons.person_rounded,
                    title: s.legReceiverName.trim().isNotEmpty
                        ? s.legReceiverName.trim()
                        : draft.receiverName.trim().isNotEmpty
                            ? draft.receiverName.trim()
                            : '#${i + 1}',
                    subtitle: s.dropoff?.fullAddress,
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ],
          ],
          const SizedBox(height: 20),
          _GoodsSection(draft: draft, notifier: notifier),
          const SizedBox(height: 24),
          CostSummaryCard(price: price),
        ] else ...[
          const SizedBox(height: 24),
          Text(l10n.paymentLabel, style: context.textTheme.titleMedium),
          const SizedBox(height: 10),
          SelectableCard(
            compact: true,
            selected: draft.paymentMethod == PaymentMethod.card,
            onTap: () => notifier
                .update((d) => d.copyWith(paymentMethod: PaymentMethod.card)),
            icon: Icons.credit_card_rounded,
            title: l10n.payWithCard,
            subtitle: '•••• 4242',
          ),
          const SizedBox(height: 10),
          SelectableCard(
            compact: true,
            selected: draft.paymentMethod == PaymentMethod.cash,
            onTap: () => notifier
                .update((d) => d.copyWith(paymentMethod: PaymentMethod.cash)),
            icon: Icons.payments_rounded,
            title: l10n.payWithCash,
          ),
        ],
      ],
    );
  }
}

class _ReviewSectionHeader extends StatelessWidget {
  const _ReviewSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style:
          context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
    );
  }
}

/// Goods value the driver collects from a receiver for the sender.
/// Independent of who pays the shipping (online, sender cash, receiver).
class _GoodsSection extends StatelessWidget {
  const _GoodsSection({required this.draft, required this.notifier});

  final OrderDraft draft;
  final OrderDraftNotifier notifier;

  String _receiverLabel(int i, StopDraft s) {
    if (s.legReceiverName.trim().isNotEmpty) return s.legReceiverName.trim();
    if (draft.receiverName.trim().isNotEmpty) return draft.receiverName.trim();
    return '#${i + 1}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: draft.collectGoods,
          onChanged: (on) => notifier.update(
            (d) => on
                ? d.copyWith(collectGoods: true)
                : d.copyWith(collectGoods: false, clearCollectAmount: true),
          ),
          title: Text(l10n.collectGoodsTitle),
          subtitle: Text(l10n.collectGoodsSubtitle),
        ),
        if (draft.collectGoods) ...[
          if (draft.stops.length > 1) ...[
            const SizedBox(height: 8),
            Text(
              l10n.whichReceiverPaysGoods,
              style: context.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            for (final (i, s) in draft.stops.indexed) ...[
              SelectableCard(
                compact: true,
                selected: draft.goodsStopIndex == i,
                onTap: () =>
                    notifier.update((d) => d.copyWith(goodsStopIndex: i)),
                icon: Icons.person_rounded,
                title: _receiverLabel(i, s),
                subtitle: s.dropoff?.fullAddress,
              ),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 8),
          TextFormField(
            initialValue: draft.collectAmount == null
                ? ''
                : draft.collectAmount!.toStringAsFixed(2),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.goodsAmountLabel,
              suffixText: l10n.currencyAed,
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
          const SizedBox(height: 8),
          // Full hint as its own text: helperText cut it to one line.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.grey500,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.goodsAmountHint,
                  style: context.textTheme.bodySmall
                      ?.copyWith(color: AppColors.grey500, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
