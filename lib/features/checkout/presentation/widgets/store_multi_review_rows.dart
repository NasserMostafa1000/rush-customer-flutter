part of 'store_multi_order_steps.dart';

class _AddrRow extends StatelessWidget {
  const _AddrRow({
    required this.label,
    required this.value,
    this.onEdit,
    this.marker = 'assets/figma/marker_pickup.svg',
  });

  final String label;
  final String value;
  final VoidCallback? onEdit;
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
        if (onEdit != null) const SizedBox(width: 12),
        if (onEdit != null)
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

  bool _showLocations = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final price = ref.watch(draftPriceProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final totalSteps = draft.stops.length + 2;
    const border = Color(0xFFE5E7E2);
    const muted = Color(0xFF898989);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Figma: soft green canvas behind nav + hero.
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFEFF6E6), Color(0xFFF8FBF6)],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      _MapBack(onTap: widget.onBack),
                      const SizedBox(width: 16),
                      _StepChip(
                        text: l10n.routeStepOf(totalSteps - 1, totalSteps),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 223,
                    height: 168,
                    child: ClipRect(
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            left: -6.94,
                            top: -21.7,
                            width: 244.95,
                            height: 251.9,
                            child: Image.asset(
                              'assets/figma/store_confirmed.png',
                              fit: BoxFit.fill,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: tr('Order ')),
                        TextSpan(
                          text: tr('Confirmed'),
                          style: const TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 32,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.storeOrderConfirmedBody,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              Container(
                height: 88,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5FAEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/figma/cubes.svg',
                      width: 32,
                      height: 32,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.storeOrdersTitle(draft.stops.length),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF245501),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.pickedFromYourStore,
                            style: const TextStyle(fontSize: 14, color: muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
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
                      label: l10n.pickupCaps,
                      value: draft.firstPickup?.fullAddress ?? '—',
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, thickness: 1, color: border),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () =>
                          setState(() => _showLocations = !_showLocations),
                      child: Row(
                        children: [
                          Expanded(
                            child: _AddrRow(
                              marker: 'assets/figma/marker_dropoff.svg',
                              label: l10n.dropoffCaps,
                              value: l10n.locationsCount(draft.stops.length),
                            ),
                          ),
                          AnimatedRotation(
                            turns: _showLocations ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: SvgPicture.asset(
                              'assets/figma/chevron_down.svg',
                              width: 24,
                              height: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_showLocations)
                      for (final (i, s) in draft.stops.indexed)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                              start: 36, top: 10),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              '${i + 1}. ${s.dropoff?.fullAddress ?? '—'}',
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CheckoutOffersRewardsCard(
                discountLabel: l10n.totalDiscount,
                discountValue: context.money(price.discount),
                onPromoTap: _promoSheet,
                loyaltyActive: draft.useLoyalty,
                onLoyaltyTap: () => notifier.update(
                  (d) => d.copyWith(useLoyalty: !d.useLoyalty),
                ),
              ),
              const SizedBox(height: 16),
              // Total the customer pays — one amount, no breakdown.
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5FAEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.totalToPay,
                        style: const TextStyle(
                          color: AppColors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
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
              FigmaTermsBox(
                checked: draft.termsAccepted,
                text: l10n.agreePackageTerms,
                onChanged: (v) =>
                    notifier.update((d) => d.copyWith(termsAccepted: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
