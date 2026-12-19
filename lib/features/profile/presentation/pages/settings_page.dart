import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/figma_choice.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../providers/profile_providers.dart';

/// Settings (EN · Preferences · Settings): everything that is not on the
/// profile — language, notifications, security, wallet, legal, sign out.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider);
    final user = ref.watch(currentUserProvider);
    final isArabic = locale.languageCode == AppConstants.arabicLocale;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: FigmaHeaderPage(
        padding: const EdgeInsets.fromLTRB(20, 40, 20, 120),
        header: RushPageChrome(
          title: l10n.settings,
          subtitle: l10n.settingsSubtitle,
        ),
        children: [
          FigmaListRow(
            title: l10n.languageLabel,
            subtitle: isArabic ? l10n.arabicShort : l10n.englishShort,
            icon: 'assets/figma/globe_list.svg',
            onTap: () => context.push(RoutePaths.language),
          ),
          if (user != null) ...[
            FigmaListRow(
              title: l10n.pushNotifications,
              subtitle: l10n.pushNotificationsHint,
              border: false,
              trailing: Switch(
                value: user.pushEnabled,
                activeTrackColor: AppColors.primary,
                activeThumbColor: AppColors.white,
                onChanged: (v) =>
                    ref.read(profileActionsProvider).update(pushEnabled: v),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7E2)),
            const SizedBox(height: 7),
            Text(
              l10n.privacySecurity.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF737373),
                height: 1.4,
              ),
            ),
            FigmaListRow(
              title: user.hasPassword ? l10n.changePassword : l10n.setPassword,
              icon: 'assets/figma/lock.svg',
              onTap: () => context.push(RoutePaths.changePassword),
            ),
              FigmaListRow(
              title: l10n.myWallet,
              icon: 'assets/figma/lock.svg',
              onTap: () => context.push(RoutePaths.payments),
            ),
              FigmaListRow(
              title: l10n.loyaltyPoint,
              icon: 'assets/figma/loyalty.svg',
              onTap: () => context.push(RoutePaths.loyalty),
            ),
              FigmaListRow(
              title: l10n.savedCards,
              icon: 'assets/figma/card_row.svg',
              onTap: () => context.push(RoutePaths.paymentMethods),
            ),
            ],
          FigmaListRow(
            title: l10n.privacyPolicy,
            icon: 'assets/figma/shield.svg',
            onTap: () => context.push(RoutePaths.privacy),
          ),
          FigmaListRow(
            title: l10n.termsAndDisclaimer,
            icon: 'assets/figma/shield.svg',
            onTap: () => context.push(RoutePaths.terms),
          ),
          FigmaListRow(
            title: l10n.helpSupport,
            subtitle: l10n.helpSupportHint,
            icon: 'assets/figma/headphones.svg',
            onTap: () => context.push(RoutePaths.support),
          ),
          FigmaListRow(
            title: l10n.menuAbout,
            icon: 'assets/figma/info_circle.svg',
            onTap: () => context.push(RoutePaths.about),
          ),
          if (user != null) ...[
              FigmaListRow(
              title: l10n.signOut,
              icon: 'assets/figma/logout.svg',
              destructive: true,
              onTap: () async {
                final ok = await confirmDialog(
                  context,
                  title: l10n.logoutConfirm,
                  confirmLabel: l10n.signOut,
                  cancelLabel: l10n.cancel,
                  destructive: true,
                );
                if (ok) {
                  await ref.read(authControllerProvider.notifier).signOut();
                }
              },
            ),
            const SizedBox(height: 18),
            Center(
              child: TextButton(
                onPressed: () => context.push(RoutePaths.deleteAccount),
                child: Text(
                  l10n.deleteAccount,
                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                ),
              ),
            ),
          ],
          Center(
            child: Text(
              l10n.appVersion(AppConstants.appVersion),
              style: context.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
