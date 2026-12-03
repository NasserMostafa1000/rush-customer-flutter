part of 'details_review_steps.dart';

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.title,
    required this.icon,
    required this.name,
    required this.phone,
    required this.onName,
    required this.onPhone,
  });

  final String title;
  final IconData icon;
  final String name;
  final String phone;
  final ValueChanged<String> onName;
  final ValueChanged<String> onPhone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RushCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 10),
              Text(title, style: context.textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: l10n.nameLabel,
            required: true,
            initialValue: name,
            textInputAction: TextInputAction.next,
            onChanged: onName,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.phoneLabel,
            required: true,
            hint: '+971 5X XXX XXXX',
            initialValue: phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: (v) => _phoneValidator(context, v),
            onChanged: onPhone,
          ),
        ],
      ),
    );
  }
}

/// Green service banner for Personal Shopping details (Figma Frame 52-3).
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
          Material(
            color: AppColors.white,
            shape: const CircleBorder(),
            elevation: 1,
            shadowColor: AppColors.black.withValues(alpha: 0.08),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: AppColors.grey800,
                ),
              ),
            ),
          ),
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
            filterQuality: FilterQuality.high,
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

class _PaidChoiceChip extends StatelessWidget {
  const _PaidChoiceChip({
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

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 6.0;
      const gap = 4.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Step 4 — promo, tip, payment and the full cost summary.
class ReviewStep extends ConsumerStatefulWidget {
  const ReviewStep({super.key, required this.serviceId});

  final int serviceId;

  @override
  ConsumerState<ReviewStep> createState() => _ReviewStepState();
}
