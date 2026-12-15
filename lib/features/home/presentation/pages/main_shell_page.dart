import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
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
      bottomNavigationBar: Padding(
        // Figma: the pill is 76% of the width, centred.
        padding: EdgeInsets.fromLTRB(
          MediaQuery.sizeOf(context).width * 0.12,
          0,
          MediaQuery.sizeOf(context).width * 0.12,
          10 + bottom,
        ),
        child: Material(
          color: AppColors.white,
          elevation: 10,
          shadowColor: AppColors.black.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(40),
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                Expanded(
                  child: _NavItem(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    label: l10n.navHome,
                    selected: index == 0,
                    onTap: () => _go(0),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.description_outlined,
                    selectedIcon: Icons.description_rounded,
                    label: l10n.navOrders,
                    selected: index == 1,
                    badge: activeCount,
                    onTap: () => _go(1),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.person_outline_rounded,
                    selectedIcon: Icons.person_rounded,
                    label: l10n.navProfile,
                    selected: index == 2,
                    onTap: () => _go(2),
                  ),
                ),
              ],
            ),
          ),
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
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    const color = AppColors.grey900;
    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 52,
      height: 44,
      decoration: BoxDecoration(
        color: selected ? AppColors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Semantics(
        label: label,
        selected: selected,
        child: Icon(selected ? selectedIcon : icon, size: 24, color: color),
      ),
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Center(
        child: badge > 0
            ? Badge(
                label: Text('$badge'),
                child: child,
              )
            : child,
      ),
    );
  }
}
