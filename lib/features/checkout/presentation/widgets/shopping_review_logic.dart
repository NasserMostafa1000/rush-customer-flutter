part of 'shopping_flow_steps.dart';

/// Promo and tip dialogs for the shopping review step.
abstract class _ShoppingReviewLogic extends ConsumerState<ShoppingReviewStep> {
  @override
  void initState() {
    super.initState();
    // Personal shopping: card only — never cash.
    Future.microtask(() {
      ref.read(orderDraftProvider(widget.serviceId).notifier).update(
            (d) => d.copyWith(paymentMethod: PaymentMethod.card),
          );
    });
  }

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
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: controller,
                hint: context.l10n.promoCode,
                autofocus: true,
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
    if (PricingRules.isValidPromo(code)) {
      notifier.update((d) => d.copyWith(promoCode: code.toUpperCase()));
      context.showSnackBar(context.l10n.promoApplied);
    } else {
      notifier.update((d) => d.copyWith(clearPromo: true));
      context.showSnackBar(context.l10n.promoInvalid, isError: true);
    }
  }

  Future<void> _customTip() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final controller = TextEditingController(
      text: draft.tip > 0 ? draft.tip.toStringAsFixed(0) : '',
    );
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.tipCustom),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          cursorColor: AppColors.primary,
          style: AppTextStyles.input,
          decoration: InputDecoration(hintText: context.l10n.tipLabel),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              double.tryParse(controller.text.trim()) ?? 0,
            ),
            child: Text(context.l10n.apply),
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
}
