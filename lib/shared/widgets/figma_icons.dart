import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/route_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../features/notifications/presentation/providers/notifications_providers.dart';

/// Icons exported from the Figma file (assets/figma). Use these instead of
/// Material icons wherever the design shows an icon.
abstract final class FigmaIcons {
  static const _d = 'assets/figma';
  static const arrowLeft = '$_d/arrow_left.svg';
  static const arrowRight = '$_d/arrow_right.svg';
  static const support = '$_d/support.svg';
  static const bell = '$_d/bell.svg';
  static const bellBadged = '$_d/bell_badged.svg';
  static const chevronDown = '$_d/chevron_down.svg';
  static const flagEn = '$_d/flag_en.svg';
  static const navHome = '$_d/nav_home.svg';
  static const navOrders = '$_d/nav_orders.svg';
  static const navProfile = '$_d/nav_profile.svg';
  static const track = '$_d/track.svg';
  static const history = '$_d/history.svg';
  static const globe = '$_d/globe.svg';
  static const globeSelected = '$_d/globe_selected.svg';
  static const radioOn = '$_d/radio_on.svg';
  static const radioOff = '$_d/radio_off.svg';
  static const camera = '$_d/camera.svg';
  static const info = '$_d/info.svg';
}

/// Figma 40px white circle with a #E5E7E2 border and a 20px icon.
class FigmaRoundIcon extends StatelessWidget {
  const FigmaRoundIcon({
    super.key,
    required this.asset,
    required this.onTap,
    this.size = 40,
    this.iconSize = 20,
    this.flipInRtl = false,
  });

  final String asset;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final bool flipInRtl;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(side: BorderSide(color: Color(0xFFE5E7E2))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Transform.flip(
              flipX: flipInRtl && rtl,
              child: SvgPicture.asset(
                asset,
                width: iconSize,
                height: iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma back button (42px) — pops, or goes home when nothing to pop.
class FigmaBack extends StatelessWidget {
  const FigmaBack({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FigmaRoundIcon(
      asset: FigmaIcons.arrowLeft,
      size: 42,
      flipInRtl: true,
      onTap: onTap ??
          () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(RoutePaths.home);
            }
          },
    );
  }
}

/// Figma support (headset) + notifications (bell, green dot when unread).
class FigmaHeaderActions extends ConsumerWidget {
  const FigmaHeaderActions({
    super.key,
    this.unread,
    this.showSupport = true,
    this.showNotifications = true,
  });

  /// Unread count; when null it is read from the notifications provider.
  final int? unread;
  final bool showSupport;
  final bool showNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int count = unread ?? ref.watch(unreadNotificationsCountProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSupport)
          FigmaRoundIcon(
            asset: FigmaIcons.support,
            onTap: () => context.push(RoutePaths.support),
          ),
        if (showSupport && showNotifications) const SizedBox(width: 4),
        if (showNotifications)
          FigmaRoundIcon(
            asset: count > 0 ? FigmaIcons.bellBadged : FigmaIcons.bell,
            onTap: () => context.push(RoutePaths.notifications),
          ),
      ],
    );
  }
}
