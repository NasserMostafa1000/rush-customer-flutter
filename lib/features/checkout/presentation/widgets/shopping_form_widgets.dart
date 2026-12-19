part of 'shopping_flow_steps.dart';

// ── Shared chrome ───────────────────────────────────────────────────────────

class _ShoppingHero extends StatelessWidget {
  const _ShoppingHero({
    required this.title,
    required this.subtitle,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      color: AppColors.primarySoft,
      padding: EdgeInsets.fromLTRB(16, top + 8, 16, 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RoundBack(onTap: onBack),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: AppColors.grey900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.grey600,
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            AssetPaths.homeShoppingBag,
            width: 88,
            height: 88,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.shopping_bag_rounded,
              size: 64,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaidChoice extends StatelessWidget {
  const _PaidChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.grey300,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected ? AppColors.primary : AppColors.grey400,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color:
                          selected ? AppColors.primaryDeep : AppColors.grey700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma 293:2307: one 52px field · "+971" #737373 · divider · number ·
/// green check when the number is valid.
class _UaePhoneRow extends StatelessWidget {
  const _UaePhoneRow({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final valid = Formatters.isValidUaeMobile(controller.text);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AppTextField(
        controller: controller,
        required: true,
        hint: '5X XXX XXXX',
        keyboardType: TextInputType.phone,
        inputFormatters: const [UaeMobileInputFormatter()],
        onChanged: onChanged,
        validator: (v) => Formatters.isValidUaeMobile(v ?? '')
            ? null
            : context.l10n.invalidPhone,
        prefix: const Padding(
          padding: EdgeInsetsDirectional.only(end: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '+971',
                style: TextStyle(color: Color(0xFF737373), fontSize: 14),
              ),
              SizedBox(width: 12),
              SizedBox(
                height: 20,
                child: VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Color(0xFFE5E7E2),
                ),
              ),
            ],
          ),
        ),
        suffix: valid
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: SvgPicture.asset(
                  'assets/figma/check.svg',
                  width: 16,
                  height: 16,
                ),
              )
            : null,
      ),
    );
  }
}
