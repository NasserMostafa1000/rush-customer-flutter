part of 'checkout_shared_widgets.dart';

/// Tip driver card with icon + pills.
class CheckoutTipCard extends StatelessWidget {
  const CheckoutTipCard({
    super.key,
    required this.selectedTip,
    required this.onSelect,
    required this.onCustom,
  });

  final double selectedTip;
  final ValueChanged<double> onSelect;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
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
              Image.asset(
                AssetPaths.iconTipDriver,
                width: 26,
                height: 26,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.volunteer_activism_outlined,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l10n.tipYourDriverOption
                            .replaceAll(RegExp(r'\s*\(.*\)\s*$'), ''),
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.grey900,
                        ),
                      ),
                      TextSpan(
                        text: ' ${l10n.invoiceOptional}',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.grey500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CheckoutTipPills(
            selectedTip: selectedTip,
            onSelect: onSelect,
            onCustom: onCustom,
            customLabel: l10n.tipCustom,
          ),
        ],
      ),
    );
  }
}
