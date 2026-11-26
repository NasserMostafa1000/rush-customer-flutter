import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/home_providers.dart';

/// Frame 94 — large Send / Receive / Personal Shopping cards.
class ServicePickerPage extends ConsumerStatefulWidget {
  const ServicePickerPage({super.key});

  @override
  ConsumerState<ServicePickerPage> createState() => _ServicePickerPageState();
}

class _ServiceOption {
  const _ServiceOption({
    required this.kind,
    required this.title,
    required this.body,
    required this.image,
    required this.icon,
  });

  final ServiceKind kind;
  final String title;
  final String body;
  final String image;
  final IconData icon;
}

class _ServicePickerPageState extends ConsumerState<ServicePickerPage> {
  ServiceKind _selected = ServiceKind.sendPackage;

  @override
  void initState() {
    super.initState();
    // Warm catalog so create-order opens without waiting on the network.
    Future.microtask(() {
      ref.read(servicesProvider);
      ref.read(transportationsProvider);
    });
  }

  List<_ServiceOption> _options(AppLocalizations l10n) => [
        _ServiceOption(
          kind: ServiceKind.sendPackage,
          title: l10n.sendPackageTitle,
          body: l10n.sendPackageBody,
          image: AssetPaths.homePackageBox,
          icon: Icons.inventory_2_outlined,
        ),
        _ServiceOption(
          kind: ServiceKind.receivePackage,
          title: l10n.receivePackageTitle,
          body: l10n.receivePackageBody,
          image: AssetPaths.homeReceiveBox,
          icon: Icons.move_to_inbox_outlined,
        ),
        _ServiceOption(
          kind: ServiceKind.personalShopping,
          title: l10n.personalShoppingTitle,
          body: l10n.personalShoppingBody,
          image: AssetPaths.homeShoppingBag,
          icon: Icons.shopping_bag_outlined,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final options = _options(l10n);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  _RoundIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => context.pop(),
                  ),
                  const Spacer(),
                  _RoundIconButton(
                    icon: Icons.headset_mic_outlined,
                    onTap: () => context.push(RoutePaths.support),
                  ),
                  const SizedBox(width: 8),
                  _RoundIconButton(
                    icon: Icons.notifications_none_rounded,
                    onTap: () => context.push(RoutePaths.notifications),
                    badge: true,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                children: [
                  for (final o in options) ...[
                    _ServiceOptionCard(
                      title: o.title,
                      body: o.body,
                      image: o.image,
                      fallbackIcon: o.icon,
                      selected: _selected == o.kind,
                      onTap: () => setState(() => _selected = o.kind),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 16 + bottom),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => context.push(
                    RoutePaths.createOrderPath(_selected.id),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                  child: Text(l10n.continueLabel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceOptionCard extends StatelessWidget {
  const _ServiceOptionCard({
    required this.title,
    required this.body,
    required this.image,
    required this.fallbackIcon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String body;
  final String image;
  final IconData fallbackIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: selected ? 3 : 0,
      shadowColor: AppColors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.grey200,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 12, 16),
          child: Row(
            children: [
              // Figma-scale product art — fills most of the card height
              SizedBox(
                width: 152,
                height: 152,
                child: Image.asset(
                  image,
                  width: 152,
                  height: 152,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) => Icon(
                    fallbackIcon,
                    color: AppColors.primary,
                    size: 72,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: AppColors.grey900,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      body,
                      style: const TextStyle(
                        color: AppColors.grey500,
                        fontSize: 15,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primary : AppColors.grey100,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 22,
                  color: selected ? AppColors.white : AppColors.grey600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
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
