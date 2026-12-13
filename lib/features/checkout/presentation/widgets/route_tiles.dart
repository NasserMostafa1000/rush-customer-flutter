part of 'delivery_route_steps.dart';

/// Tap-to-select location row.
class LocationTile extends StatelessWidget {
  const LocationTile({
    super.key,
    required this.label,
    required this.place,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Place? place;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RushCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 16,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.textTheme.labelLarge),
                const SizedBox(height: 2),
                Text(
                  place?.fullAddress ?? l10n.selectLocation,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: place == null ? AppColors.grey500 : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
        ],
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    required this.index,
    required this.isLast,
    required this.title,
    required this.removeTooltip,
    required this.child,
    this.onRemove,
  });

  final int index;
  final bool isLast;
  final String title;
  final String removeTooltip;
  final Widget child;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: RushCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(title, style: context.textTheme.titleSmall),
                const Spacer(),
                if (onRemove != null)
                  IconButton(
                    tooltip: removeTooltip,
                    onPressed: onRemove,
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _AddStopButton extends StatelessWidget {
  const _AddStopButton({
    required this.label,
    required this.counter,
    required this.onTap,
  });

  final String label;
  final String counter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add_rounded),
        label: Text('$label ($counter)'),
      ),
    );
  }
}

extension _RouteReceiverFields on RouteStep {
  List<Widget> _receiverFields(
    BuildContext context,
    OrderDraft draft,
    OrderDraftNotifier notifier,
  ) {
    final l10n = context.l10n;
    return [
      const SizedBox(height: 20),
      Text(
        l10n.receiverDetails,
        style: context.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 12),
      AppTextField(
        label: l10n.fullName,
        required: true,
        initialValue: draft.receiverName,
        onChanged: (v) => notifier.update((d) => d.copyWith(receiverName: v)),
      ),
      const SizedBox(height: 12),
      AppTextField(
        label: l10n.mobileNumber,
        required: true,
        hint: '5X XXX XXXX',
        prefixText: '+971',
        initialValue: UaeMobileInputFormatter.localDigits(draft.receiverPhone),
        keyboardType: TextInputType.phone,
        inputFormatters: const [UaeMobileInputFormatter()],
        validator: (v) =>
            Formatters.isValidUaeMobile(v ?? '') ? null : l10n.invalidPhone,
        onChanged: (v) => notifier.update((d) => d.copyWith(receiverPhone: v)),
      ),
      const SizedBox(height: 12),
      AppTextField(
        label: l10n.deliveryNotes,
        hint: l10n.notesHint,
        initialValue: draft.notes,
        maxLines: 3,
        maxLength: 200,
        onChanged: (v) => notifier.update((d) => d.copyWith(notes: v)),
      ),
    ];
  }
}
