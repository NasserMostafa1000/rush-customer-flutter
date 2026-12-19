part of 'checkout_shared_widgets.dart';

/// Figma "Tip Your driver" (373:4020): 105 tall, radius 12, E5E7E2 border.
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
      padding: const EdgeInsets.fromLTRB(19, 15, 21, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/figma/hand_coins.svg',
                width: 24,
                height: 24,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.tipYourDriverOption
                    .replaceAll(RegExp(r'\s*\(.*\)\s*$'), ''),
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                l10n.invoiceOptional,
                style: const TextStyle(
                  color: Color(0xFF919191),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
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
