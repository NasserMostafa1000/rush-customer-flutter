import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../../orders/presentation/providers/orders_providers.dart';

/// Figma bottom bar: floating pill · Home · Orders · Profile (icons only;
/// the label stays for screen readers).
class MainShellPage extends ConsumerWidget {
  const MainShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final activeCount =
        ref.watch(activeOrdersProvider).valueOrNull?.length ?? 0;
    final index = navigationShell.currentIndex;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: navigationShell,
      extendBody: true,
      // Figma 287:1812: 285 × 56 white pill, #E5E7E2 border, radius 62,
      // three 71 × 46 slots 15 apart; the active one is #F5FFE3.
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: 37 + bottom * 0.4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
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
                  _NavItem(
                    icon: FigmaIcons.navHome,
                    label: l10n.navHome,
                    selected: index == 0,
                    onTap: () => _go(0),
                  ),
                  const SizedBox(width: 15),
                  _NavItem(
                    icon: FigmaIcons.navOrders,
                    label: l10n.navOrders,
                    selected: index == 1,
                    badge: activeCount,
                    onTap: () => _go(1),
                  ),
                  const SizedBox(width: 15),
                  _NavItem(
                    icon: FigmaIcons.navProfile,
                    label: l10n.navProfile,
                    selected: index == 2,
                    onTap: () => _go(2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _go(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final glyph = SvgPicture.asset(icon, width: 24, height: 24);
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(34),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 71,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF5FFE3) : Colors.transparent,
            borderRadius: BorderRadius.circular(34),
          ),
          child: badge > 0
              ? Badge(label: Text('$badge'), child: glyph)
              : glyph,
        ),
      ),
    );
  }
}
