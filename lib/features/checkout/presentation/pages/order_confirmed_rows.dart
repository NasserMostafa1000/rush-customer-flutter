part of 'order_confirmed_page.dart';

/// Figma transaction row (161:2551): 18px icon, 12.6 label, 12.3 w600 value.
class _TxnRow extends StatelessWidget {
  const _TxnRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final String icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          SvgPicture.asset(icon, width: 18, height: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF222222),
                fontSize: 12.6,
                height: 1.35,
              ),
            ),
          ),
          value,
        ],
      ),
    );
  }
}

/// Figma floating nav pill (253:186): 285×56, radius 62, three 24px icons.
class _BottomPill extends StatelessWidget {
  const _BottomPill();

  @override
  Widget build(BuildContext context) {
    Widget item(String asset, String path) => InkWell(
          borderRadius: BorderRadius.circular(34),
          onTap: () => context.go(path),
          child: SizedBox(
            width: 71,
            height: 46,
            child:
                Center(child: SvgPicture.asset(asset, width: 24, height: 24)),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Center(
        child: Container(
          width: 285,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(62),
            border: Border.all(color: const Color(0xFFE5E7E2)),
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 2.1),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              item(FigmaIcons.navHome, RoutePaths.home),
              const SizedBox(width: 15),
              item(FigmaIcons.navOrders, RoutePaths.orders),
              const SizedBox(width: 15),
              item(FigmaIcons.navProfile, RoutePaths.profile),
            ],
          ),
        ),
      ),
    );
  }
}
