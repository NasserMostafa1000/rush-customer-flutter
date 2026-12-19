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
      (
        AddressLabel.home,
        'assets/figma/place_home.svg',
        l10n.labelHome,
        'home'
      ),
      (AddressLabel.work, 'assets/figma/briefcase.svg', l10n.labelWork, 'work'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7E2)),
      ),
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFE5E7E2)),
            ListTile(
              // Figma 293:2412: 48px rows, 24px icon, 14 semibold label.
              dense: true,
              minTileHeight: 48,
              contentPadding: const EdgeInsets.symmetric(horizontal: 23),
              horizontalTitleGap: 8,
              minLeadingWidth: 24,
              leading: SvgPicture.asset(r.$2, width: 24, height: 24),
              title: Text(
                r.$3,
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: find(r.$1) == null
                  ? null
                  : Text(
                      find(r.$1)!.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              trailing: i == 0
                  ? SvgPicture.asset(
                      'assets/figma/bookmark.svg',
                      width: 22,
                      height: 22,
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
