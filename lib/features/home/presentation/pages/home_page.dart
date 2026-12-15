import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/ai_assistant_button.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../profile/presentation/providers/language_actions.dart';

part 'home_header_widgets.dart';
part 'home_route_map.dart';

/// Home — Figma Home, one fixed screen (no scroll): hero, Deliver card,
/// Track / History tiles and the route map behind the bottom bar.
///
/// Every position is a fraction of the screen measured on the Figma frame,
/// and sizes scale with the width, so any phone shows the same layout.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _bg = Color(0xFFF7F7F5);
  static const _headlineGreen = Color(0xFF6B9608);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: _bg,
      body: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight;
          // Figma frame is 268 wide; everything scales from it.
          final s = (box.maxWidth / 268).clamp(1.0, 1.8);
          final side = box.maxWidth * 0.03 + 6;
          double y(double f) => h * f;

          return Stack(
            children: [
              // Hero photo, top ~half of the screen.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: y(0.50),
                child: Image.asset(
                  AssetPaths.homeHeroScooter,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0.45, 0.1),
                  filterQuality: FilterQuality.high,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.primarySoft),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: y(0.36),
                height: y(0.15),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [_bg.withValues(alpha: 0), _bg],
                    ),
                  ),
                ),
              ),
              // Route map behind the bottom part of the screen.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: y(0.24),
                child: _HomeRouteMap(height: y(0.24)),
              ),
              // Top bar.
              Positioned(
                top: top + 8,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    Image.asset(
                      AssetPaths.logoWordmark,
                      height: 22 * s,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Text(
                        'RUSH',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          color: AppColors.primary,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const Spacer(),
                    _LangPill(
                      label: isAr ? 'Ar' : l10n.langEnglishShort,
                      isArabic: isAr,
                      onTap: () => changeAppLanguage(ref, isAr ? 'en' : 'ar'),
                    ),
                    const SizedBox(width: 8),
                    const AiAssistantButton(),
                    const SizedBox(width: 8),
                    _CircleAction(
                      icon: Icons.headset_mic_outlined,
                      onTap: () => context.push(RoutePaths.support),
                    ),
                    const SizedBox(width: 8),
                    _CircleAction(
                      icon: Icons.notifications_none_rounded,
                      badgeCount: unread,
                      onTap: () => context.push(RoutePaths.notifications),
                    ),
                  ],
                ),
              ),
              // Headline.
              PositionedDirectional(
                start: side + 4,
                end: box.maxWidth * 0.3,
                top: y(0.225),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${l10n.homeFastSafe}\n',
                        style: const TextStyle(color: AppColors.grey900),
                      ),
                      TextSpan(
                        text: l10n.homeAnywhere,
                        style: const TextStyle(color: _headlineGreen),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 22 * s,
                    height: 1.15,
                  ),
                ),
              ),
              // Deliver a Package.
              Positioned(
                left: side,
                right: side,
                top: y(0.38),
                height: y(0.165),
                child: _DeliverCard(
                  scale: s,
                  title: l10n.deliverAPackage,
                  body: l10n.deliverAPackageBody,
                  cta: l10n.deliverNow,
                  onTap: () => context.push(RoutePaths.servicePicker),
                ),
              ),
              Positioned(
                left: side,
                right: side,
                top: y(0.565),
                height: y(0.095),
                child: _LinkTile(
                  scale: s,
                  icon: Icons.local_shipping_outlined,
                  image: AssetPaths.trackPackageIcon,
                  title: l10n.trackPackage,
                  body: l10n.trackPackageBody,
                  onTap: () => context.go(RoutePaths.orders),
                ),
              ),
              Positioned(
                left: side,
                right: side,
                top: y(0.677),
                height: y(0.095),
                child: _LinkTile(
                  scale: s,
                  icon: Icons.history_rounded,
                  title: l10n.deliveryHistory,
                  body: l10n.deliveryHistoryBody,
                  onTap: () => context.go(RoutePaths.orders),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
