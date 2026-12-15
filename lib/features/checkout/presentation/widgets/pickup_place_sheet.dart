part of 'shopping_flow_steps.dart';

/// Figma: saved Home / Work rows under the pickup field.
class _SavedPlacesList extends ConsumerWidget {
  const _SavedPlacesList({required this.onPick});

  final ValueChanged<Place> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saved = ref.watch(addressesProvider).valueOrNull ?? const [];
    SavedAddress? find(AddressLabel label) {
      for (final a in saved) {
        if (a.label == label) return a;
      }
      return null;
    }

    final rows = [
      (AddressLabel.home, Icons.home_outlined, l10n.labelHome, 'home'),
      (AddressLabel.work, Icons.work_outline_rounded, l10n.labelWork, 'work'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.grey200),
            ListTile(
              dense: true,
              leading: Icon(r.$2, color: AppColors.primary),
              title: Text(
                r.$3,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: find(r.$1) == null
                  ? null
                  : Text(
                      find(r.$1)!.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              trailing: i == 0
                  ? const Icon(
                      Icons.bookmark_border_rounded,
                      color: AppColors.primary,
                    )
                  : null,
              onTap: () {
                final a = find(r.$1);
                if (a == null) {
                  // Not saved yet: pick it on the map as this type.
                  onPick(
                    Place(
                      name: r.$4,
                      address: '',
                      latitude: 0,
                      longitude: 0,
                      placeType: r.$4,
                    ),
                  );
                } else {
                  onPick(a.toPlace().copyWith(placeType: r.$4));
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
