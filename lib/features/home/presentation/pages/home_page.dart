import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../profile/presentation/providers/language_actions.dart';

part 'home_header_widgets.dart';

/// Home — Figma node 287:1811 (390 × 844). One fixed screen: photo
/// background, logo + language + support + bell, headline, Deliver card,
/// Track / History tiles. Sizes scale with the screen width.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      body: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final h = box.maxHeight;
          final s = w / 390;
          double y(double figmaY) => figmaY * h / 844;

          return Stack(
            children: [
              // Background photo (Figma: 126.79% × 126.66%, offset
              // -22.91% / -18.96%) with a soft white sheen.
              Positioned(
                left: -0.2291 * w,
                top: -0.1896 * h,
                width: 1.2679 * w,
                height: 1.2666 * h,
                child: Image.asset(
                  'assets/figma/home_bg.png',
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                  gaplessPlayback: true,
                ),
              ),
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-0.85, -1),
                        end: Alignment(0.85, 1),
                        stops: [0.056, 0.605],
                        colors: [Color(0x4DFFFFFF), Color(0x00FFFFFF)],
                      ),
                    ),
                  ),
                ),
              ),
              // Top bar: logo 162 × 40 · language · support · bell.
              Positioned(
                top: top + 8 < 40 ? 40 : top + 8,
                left: 20 * s,
                right: 20 * s,
                child: Row(
                  children: [
                    Image.asset(
                      'assets/figma/rush_mark.png',
                      width: 162 * s,
                      height: 40 * s,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.high,
                    ),
                    const Spacer(),
                    _LangPill(
                      label: isAr ? 'Ar' : l10n.langEnglishShort,
                      isArabic: isAr,
                      onTap: () => changeAppLanguage(ref, isAr ? 'en' : 'ar'),
                    ),
                    const SizedBox(width: 4),
                    FigmaHeaderActions(unread: unread),
                  ],
                ),
              ),
              // Headline 36 bold, second line #65A30D.
              PositionedDirectional(
                start: 20 * s,
                end: 20 * s,
                top: y(168),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${l10n.homeFastSafe}\n',
                        style: const TextStyle(color: AppColors.black),
                      ),
                      TextSpan(
                        text: l10n.homeAnywhere,
                        style: const TextStyle(color: Color(0xFF65A30D)),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 36 * s,
                    height: 1.4,
                  ),
                ),
              ),
              // Deliver card (140) · Track (80) · History (80), gap 16.
              Positioned(
                left: 20 * s,
                right: 20 * s,
                top: y(325),
                child: Column(
                  children: [
                    _DeliverCard(
                      scale: s,
                      title: l10n.deliverAPackage,
                      body: l10n.deliverAPackageBody,
                      cta: l10n.deliverNow,
                      onTap: () => context.push(RoutePaths.servicePicker),
                    ),
                    SizedBox(height: 16 * s),
                    _LinkTile(
                      scale: s,
                      icon: FigmaIcons.track,
                      title: l10n.trackPackage,
                      body: l10n.trackPackageBody,
                      onTap: () => context.go(RoutePaths.orders),
                    ),
                    SizedBox(height: 16 * s),
                    _LinkTile(
                      scale: s,
                      icon: FigmaIcons.history,
                      title: l10n.deliveryHistory,
                      body: l10n.deliveryHistoryBody,
                      onTap: () => context.go(RoutePaths.orders),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
