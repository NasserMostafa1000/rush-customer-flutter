part of 'shopping_flow_steps.dart';

class _RoundBack extends StatelessWidget {
  const _RoundBack({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FigmaRoundIcon(
      asset: FigmaIcons.arrowLeft,
      flipInRtl: true,
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
    );
  }
}

/// Figma step badge (293:2276): #FFFFFFED pill, 12 medium black.
class _StepPill extends StatelessWidget {
  const _StepPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xEDFFFFFF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
          color: AppColors.black,
        ),
      ),
    );
  }
}

class _MapPinLabel extends StatelessWidget {
  const _MapPinLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
        const Icon(
          Icons.location_on_rounded,
          color: AppColors.primary,
          size: 36,
        ),
      ],
    );
  }
}

/// Figma 0:414: 24px route marker · 11 medium #737373 caps label ·
/// 14 medium address · 12 medium underlined #245501 "Edit".
class _AddressEditRow extends StatelessWidget {
  const _AddressEditRow({
    required this.label,
    required this.value,
    required this.onEdit,
    this.dotAsset,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;
  final String? dotAsset;

  @override
  Widget build(BuildContext context) {
    final marker = dotAsset;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (marker != null) ...[
          marker.endsWith('.svg')
              ? SvgPicture.asset(marker, width: 24, height: 24)
              : Image.asset(marker, width: 24, height: 24),
          const SizedBox(width: 12),
        ],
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
                value,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 19 / 14,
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
              color: Color(0xFF245501),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF245501),
            ),
          ),
        ),
      ],
    );
  }
}

class _CostLine extends StatelessWidget {
  const _CostLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
          Text(
            value,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma page 1 after Confirm route — preferences + notes + terms.
class ShoppingPackageNotesStep extends ConsumerStatefulWidget {
  const ShoppingPackageNotesStep({
    super.key,
    required this.serviceId,
    required this.onBack,
    this.formKey,
  });

  final int serviceId;
  final VoidCallback onBack;

  /// Send-a-Package flow: adds the required "What's inside?" field.
  final GlobalKey<FormState>? formKey;

  @override
  ConsumerState<ShoppingPackageNotesStep> createState() =>
      _ShoppingPackageNotesStepState();
}
