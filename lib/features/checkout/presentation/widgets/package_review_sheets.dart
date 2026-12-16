part of 'shopping_flow_steps.dart';

/// Promo code and custom tip sheets for [PackageReviewStep].
extension _PackageReviewSheets on _PackageReviewStepState {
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
}
