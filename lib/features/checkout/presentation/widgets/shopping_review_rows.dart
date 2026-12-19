part of 'shopping_flow_steps.dart';

class _RoundIconBtn extends StatelessWidget {
  const _RoundIconBtn({
    required this.icon,
    required this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: AppColors.black.withValues(alpha: 0.08),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.grey800),
              if (badge)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma review section: heading with "Edit", content, then a divider.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.title,
    required this.onEdit,
    required this.child,
  });

  final String title;
  final VoidCallback onEdit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FigmaEditHeading(
          title: title,
          editLabel: context.l10n.edit,
          onEdit: onEdit,
        ),
        const SizedBox(height: 10),
        child,
        const SizedBox(height: 14),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7E2)),
      ],
    );
  }
}

/// Figma location row (0:204): 24px marker, 11 label, 14 address, 12 contact.
class _LocRow extends StatelessWidget {
  const _LocRow({
    required this.label,
    required this.address,
    this.contact,
    this.dotAsset,
  });

  final String label;
  final String address;
  final String? contact;
  final String? dotAsset;

  @override
  Widget build(BuildContext context) {
    final asset = dotAsset ?? 'assets/figma/marker_pickup.svg';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (asset.endsWith('.svg'))
          SvgPicture.asset(asset, width: 24, height: 24)
        else
          Image.asset(asset, width: 24, height: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF737373),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                address,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 19 / 14,
                ),
              ),
              if (contact != null && contact!.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  contact!,
                  style: const TextStyle(
                    color: Color(0xFF737373),
                    fontSize: 12,
                    height: 17 / 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
