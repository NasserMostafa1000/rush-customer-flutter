part of 'store_multi_order_steps.dart';

class _AddrRow extends StatelessWidget {
  const _AddrRow({
    required this.label,
    required this.value,
    required this.onEdit,
    this.marker = 'assets/figma/marker_pickup.svg',
  });

  final String label;
  final String value;
  final VoidCallback onEdit;
  final String marker;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(marker, width: 24, height: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF737373),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  height: 19 / 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: onEdit,
          child: Text(
            context.l10n.edit,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF245501),
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF245501),
            ),
          ),
        ),
      ],
    );
  }
}

/// Figma screen 7 — order confirmed review + offers + terms.
class StoreMultiReviewStep extends ConsumerStatefulWidget {
  const StoreMultiReviewStep({
    super.key,
    required this.serviceId,
    required this.onBack,
  });

  final int serviceId;
  final VoidCallback onBack;

  @override
  ConsumerState<StoreMultiReviewStep> createState() =>
      _StoreMultiReviewStepState();
}

class _StoreMultiReviewStepState extends ConsumerState<StoreMultiReviewStep> {
  Future<void> _promoSheet() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final controller = TextEditingController(text: draft.promoCode ?? '');
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.applyPromoCode,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: controller,
                hint: context.l10n.promoCode,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                  child: Text(context.l10n.apply),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || code == null) return;
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    if (code.isEmpty) {
      notifier.update((d) => d.copyWith(clearPromo: true));
      return;
    }
    notifier.update((d) => d.copyWith(promoCode: code.toUpperCase()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final price = ref.watch(draftPriceProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final totalSteps = draft.stops.length + 2;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            CheckoutRoundIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: widget.onBack,
            ),
            const SizedBox(width: 10),
            _StepChip(text: l10n.routeStepOf(totalSteps - 1, totalSteps)),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: Image.asset(
            AssetPaths.storeMultiHero,
            height: 120,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.storefront_rounded,
              size: 96,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: tr('Order '),
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: tr('Confirmed'),
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.orderConfirmedBody,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: AppColors.grey500,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.ordersPickedFromStore(draft.stops.length),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _AddrRow(
                label: l10n.pickupLocation,
                value: draft.firstPickup?.fullAddress ?? '—',
                onEdit: widget.onBack,
              ),
              const SizedBox(height: 8),
              _AddrRow(
                label: l10n.dropoffLocation,
                value: l10n.locationsCount(draft.stops.length),
                onEdit: widget.onBack,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        CheckoutOffersRewardsCard(
          discountLabel: l10n.totalDiscount,
          discountValue: context.money(price.discount),
          onPromoTap: _promoSheet,
          loyaltyActive: draft.useLoyalty,
          onLoyaltyTap: () => notifier.update(
            (d) => d.copyWith(useLoyalty: !d.useLoyalty),
          ),
        ),
        const SizedBox(height: 14),
        CheckboxListTile(
          value: draft.termsAccepted,
          onChanged: (v) =>
              notifier.update((d) => d.copyWith(termsAccepted: v ?? false)),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          activeColor: AppColors.primary,
          title: Text(
            l10n.agreePackageTerms,
            style: const TextStyle(fontSize: 13, height: 1.35),
          ),
        ),
      ],
    );
  }
}
