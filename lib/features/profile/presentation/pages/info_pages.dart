import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rush_logo.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';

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

    final socials = <(IconData, String)>[
      (Icons.camera_alt_outlined, 'Instagram'),
      (Icons.facebook_rounded, 'Facebook'),
      (Icons.music_note_rounded, 'TikTok'),
      (Icons.business_center_outlined, 'LinkedIn'),
      (Icons.alternate_email_rounded, 'X'),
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
          Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.grey200),
            ),
            child: Column(
              children: [
                const RushLogo(size: 92),
                const SizedBox(height: 14),
                Text(
                  l10n.appName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryDeep,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.appVersion(AppConstants.appVersion),
                  style: const TextStyle(color: AppColors.grey500, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.aboutTagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.grey700,
                    height: 1.45,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.deliveringAcross,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.grey500, fontSize: 13),
                ),
              ],
            ),
          ),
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
                    const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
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
            style: const TextStyle(color: AppColors.grey500, fontSize: 13, height: 1.35),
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
                        child: Icon(socials[i].$1, color: AppColors.primary, size: 24),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Text(
            l10n.termsTagline,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey400, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryDeep),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.grey900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(
                    color: AppColors.grey600,
                    height: 1.45,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.grey900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(color: AppColors.grey500, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
            ],
          ),
        ),
      ),
    );
  }
}

/// Privacy Policy — section cards (Rush 4).
class PrivacyPage extends ConsumerWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;

    final sections = <(IconData, String, String, String)>[
      (Icons.verified_user_outlined, l10n.privacyCollectTitle, l10n.privacyCollectBody, l10n.privacyCollectDetail),
      (Icons.layers_outlined, l10n.privacyUseTitle, l10n.privacyUseBody, l10n.privacyUseDetail),
      (Icons.lock_outline_rounded, l10n.privacySecurityTitle, l10n.privacySecurityBody, l10n.privacySecurityDetail),
      (Icons.groups_outlined, l10n.privacyShareTitle, l10n.privacyShareBody, l10n.privacyShareDetail),
      (Icons.cookie_outlined, l10n.privacyCookiesTitle, l10n.privacyCookiesBody, l10n.privacyCookiesDetail),
    ];

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
        children: [
          RushPageChrome(
            title: l10n.privacyPolicy,
            unread: unread,
          ),
          const SizedBox(height: 8),
          const Center(
            child: Icon(Icons.shield_outlined, size: 72, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.privacyPolicy,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.privacySubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey500, height: 1.4),
          ),
          const SizedBox(height: 20),
          for (final s in sections) ...[
            _PrivacyTile(
              icon: s.$1,
              title: s.$2,
              subtitle: s.$3,
              detail: s.$4,
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.privacyAgreeBanner,
                    style: const TextStyle(
                      color: AppColors.grey800,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.privacyLastUpdated,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey400, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _PrivacyTile extends StatelessWidget {
  const _PrivacyTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            backgroundColor: AppColors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            builder: (ctx) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.grey900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: AppColors.grey700,
                      height: 1.45,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primaryDeep, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.grey900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.grey500,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
            ],
          ),
        ),
      ),
    );
  }
}

/// Terms of Service & Disclaimer (Rush 4) — full legal copy.
class TermsPage extends ConsumerWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;

    final points = <(String, String)>[
      (l10n.termsPoint1Title, l10n.termsPoint1Body),
      (l10n.termsPoint2Title, l10n.termsPoint2Body),
      (l10n.termsPoint3Title, l10n.termsPoint3Body),
      (l10n.termsPoint4Title, l10n.termsPoint4Body),
      (l10n.termsPoint5Title, l10n.termsPoint5Body),
      (l10n.termsPoint6Title, l10n.termsPoint6Body),
    ];

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
        children: [
          RushPageChrome(
            title: l10n.helpSupport,
            subtitle: l10n.termsAndDisclaimer,
            unread: unread,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Icon(
              Icons.assignment_turned_in_outlined,
              size: 64,
              color: AppColors.primary.withValues(alpha: 0.85),
            ),
          ),
          Text(
            l10n.termsAndDisclaimer,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.grey900,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.termsImportantNotice,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.termsIntro,
            style: const TextStyle(color: AppColors.grey600, height: 1.4, fontSize: 13),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < points.length; i++) ...[
            Text(
              '${i + 1}. ${points[i].$1}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppColors.grey900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              points[i].$2,
              style: const TextStyle(color: AppColors.grey600, height: 1.45, fontSize: 13),
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.rushDeliveryServices,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.termsTagline,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey400, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
