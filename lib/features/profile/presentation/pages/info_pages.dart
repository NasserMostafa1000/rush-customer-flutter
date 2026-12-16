import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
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
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;

    final pillars = <(IconData, String)>[
      (Icons.bolt_rounded, l10n.aboutPillarFast),
      (Icons.verified_user_outlined, l10n.aboutPillarSafe),
      (Icons.support_agent_rounded, l10n.aboutPillarSupport),
    ];

    final why = <String>[
      l10n.aboutWhy1,
      l10n.aboutWhy2,
      l10n.aboutWhy3,
    ];

    final socials = <(String, String, IconData)>[
      (AssetPaths.iconSocialInstagram, 'Instagram', Icons.camera_alt_outlined),
      (AssetPaths.iconSocialFacebook, 'Facebook', Icons.facebook_rounded),
      (AssetPaths.iconSocialTikTok, 'TikTok', Icons.music_note_rounded),
      (
        AssetPaths.iconSocialLinkedIn,
        'LinkedIn',
        Icons.business_center_outlined
      ),
      (AssetPaths.iconSocialX, 'X', Icons.close_rounded),
    ];

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
        children: [
          RushPageChrome(
            title: l10n.menuAbout,
            subtitle: l10n.aboutTagline,
            unread: unread,
          ),
          const SizedBox(height: 18),
          _aboutHero(context),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < pillars.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(pillars[i].$1, color: AppColors.primary, size: 26),
                        const SizedBox(height: 8),
                        Text(
                          pillars[i].$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.grey800,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          _InfoBlock(
            title: l10n.aboutMissionTitle,
            body: l10n.aboutMissionBody,
            icon: Icons.flag_outlined,
          ),
          const SizedBox(height: 12),
          _InfoBlock(
            title: l10n.aboutVisionTitle,
            body: l10n.aboutVisionBody,
            icon: Icons.visibility_outlined,
          ),
          const SizedBox(height: 18),
          Text(
            l10n.aboutWhyTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.grey900,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in why)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.grey200),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: AppColors.grey800,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 18),
          Text(
            l10n.aboutContactTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.grey900,
            ),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.phone_outlined,
            title: l10n.callUs,
            subtitle: l10n.supportPhoneMasked,
            onTap: () async {
              await Clipboard.setData(const ClipboardData(text: '+9718007874'));
              if (context.mounted) context.showSnackBar(l10n.codeCopied);
            },
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.mail_outline_rounded,
            title: l10n.emailUs,
            subtitle: l10n.supportEmail,
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: l10n.supportEmail));
              if (context.mounted) context.showSnackBar(l10n.codeCopied);
            },
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.chat_bubble_outline_rounded,
            title: l10n.chatWithUs,
            subtitle: l10n.whatsappSupport,
            onTap: () => context.push(RoutePaths.support),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                l10n.followUs,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.followUsHint,
            style: const TextStyle(
              color: AppColors.grey500,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < socials.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Material(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => context.showSnackBar(l10n.comingSoon),
                      child: SizedBox(
                        height: 56,
                        child: Center(
                          child: Image.asset(
                            socials[i].$1,
                            width: 28,
                            height: 28,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                            errorBuilder: (_, __, ___) => Icon(
                              socials[i].$3,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Image.asset(
            AssetPaths.skylineGreen,
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.termsTagline,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.black, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
