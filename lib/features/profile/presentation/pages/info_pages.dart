import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../providers/legal_content_provider.dart';

part 'info_blocks.dart';
part 'remote_legal_page.dart';

/// About Rush — full brand story from Rush (4) Figma.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    const ink = Color(0xFF062509);
    const grey = Color(0xFF595E64);

    Widget pillar(String icon, String label) => Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(5, 17, 5, 12),
            child: Column(
              children: [
                SvgPicture.asset(icon, width: 28, height: 28),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        );
    const vDivider = SizedBox(
      height: 61,
      child: VerticalDivider(width: 1, color: Color(0xFFE1EED3)),
    );

    Widget block(String icon, String title, String body) => Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: const Color(0xFFE9EEE4), width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F8E9),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: SvgPicture.asset(icon, width: 30, height: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    Text(
                      body,
                      style: const TextStyle(
                        color: grey,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    Widget contact(String icon, String title, String sub, VoidCallback on) =>
        Expanded(
          child: Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.primary),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: on,
              child: SizedBox(
                height: 86,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(icon, width: 24, height: 24),
                    Text(
                      title,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Color(0xFF171717),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.6,
                      ),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF898989),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

    const socials = [
      'assets/figma/a_instagram.svg',
      'assets/figma/a_facebook.svg',
      'assets/figma/a_tiktok.svg',
      'assets/figma/a_linkedin.svg',
      'assets/figma/a_twitter.svg',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFBFDFC),
      body: ListView(
        padding: EdgeInsets.fromLTRB(0, top + 8 < 43 ? 43 : top + 8, 0, 0),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                FigmaRoundIcon(
                  asset: FigmaIcons.arrowLeft,
                  size: 35,
                  flipInRtl: true,
                  onTap: () => context.canPop()
                      ? context.pop()
                      : context.go(RoutePaths.settings),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    l10n.menuAbout,
                    style: const TextStyle(color: ink, fontSize: 16),
                  ),
                ),
                const FigmaHeaderActions(),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 20, end: 15),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.menuAbout,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        l10n.aboutTagline,
                        style: const TextStyle(
                          color: grey,
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Container(
                        width: 55,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFF63A600),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                ),
                const _SheetCrop(
                  width: 154.7,
                  height: 133,
                  left: -1.426,
                  top: -0.7491,
                  w: 2.5207,
                  h: 6.3436,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 19),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF2F8E9),
                borderRadius: BorderRadius.circular(21),
              ),
              child: Row(
                children: [
                  pillar('assets/figma/a_zap.svg', l10n.aboutPillarFast),
                  vDivider,
                  pillar('assets/figma/a_shield.svg', l10n.aboutPillarSafe),
                  vDivider,
                  pillar(
                    'assets/figma/a_headset.svg',
                    l10n.aboutPillarSupport,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 17),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Column(
              children: [
                block(
                  'assets/figma/a_target.svg',
                  l10n.aboutMissionTitle,
                  l10n.aboutMissionBody,
                ),
                const SizedBox(height: 10),
                block(
                  'assets/figma/a_eye.svg',
                  l10n.aboutVisionTitle,
                  l10n.aboutVisionBody,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(13, 12, 8, 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F9ED),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  const _SheetCrop(
                    width: 103,
                    height: 100,
                    left: -0.2444,
                    top: -5.7248,
                    w: 3.7867,
                    h: 8.4679,
                  ),
                  const SizedBox(width: 12),
                  const SizedBox(
                    height: 91,
                    child: VerticalDivider(width: 1, color: Color(0xFFE1EED3)),
                  ),
                  const SizedBox(width: 19),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aboutWhyTitle,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 4),
                        for (final w in [
                          l10n.aboutWhy1,
                          l10n.aboutWhy2,
                          l10n.aboutWhy3,
                        ])
                          SizedBox(
                            height: 24,
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/figma/a_check.svg',
                                  width: 21,
                                  height: 21,
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Text(
                                    w,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: grey,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 21),
            child: Row(
              children: [
                contact(
                  'assets/figma/a_call.svg',
                  l10n.callUs,
                  l10n.supportPhoneMasked,
                  () async {
                    await Clipboard.setData(
                      const ClipboardData(text: '+9718007874'),
                    );
                    if (context.mounted) context.showSnackBar(l10n.codeCopied);
                  },
                ),
                const SizedBox(width: 8),
                contact(
                  'assets/figma/a_email.svg',
                  l10n.emailUs,
                  l10n.supportEmail,
                  () async {
                    await Clipboard.setData(
                      ClipboardData(text: l10n.supportEmail),
                    );
                    if (context.mounted) context.showSnackBar(l10n.codeCopied);
                  },
                ),
                const SizedBox(width: 8),
                contact(
                  'assets/figma/a_whatsapp.svg',
                  l10n.whatsappSupport,
                  l10n.chatWithUs,
                  () => context.push(RoutePaths.support),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 21),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Container(width: 5, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.followUs,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                height: 1.6,
                              ),
                            ),
                            Text(
                              l10n.followUsHint,
                              style: const TextStyle(
                                color: AppColors.black,
                                fontSize: 12,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final s in socials)
                      Material(
                        color: const Color(0xFFF2F8E9),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => context.showSnackBar(l10n.comingSoon),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: SvgPicture.asset(s, width: 24, height: 24),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _SheetCrop(
            width: 390,
            height: 137.6,
            left: 0,
            top: -5.1329,
            w: 1,
            h: 6.1329,
            stretch: true,
          ),
        ],
      ),
    );
  }
}

/// Crop of the shared About artwork sheet, positioned like Figma's
/// percentage-based image fills.
class _SheetCrop extends StatelessWidget {
  const _SheetCrop({
    required this.width,
    required this.height,
    required this.left,
    required this.top,
    required this.w,
    required this.h,
    this.stretch = false,
  });

  final double width;
  final double height;
  final double left;
  final double top;
  final double w;
  final double h;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final bw = stretch ? c.maxWidth : width;
        final bh = stretch ? height * bw / width : height;
        return ClipRect(
          child: SizedBox(
            width: bw,
            height: bh,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: left * bw,
                  top: top * bh,
                  width: w * bw,
                  height: h * bh,
                  child: Image.asset(
                    'assets/figma/about_sheet.png',
                    fit: BoxFit.fill,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
