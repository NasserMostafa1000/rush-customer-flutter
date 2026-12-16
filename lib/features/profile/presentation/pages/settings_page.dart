import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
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
    final top = MediaQuery.paddingOf(context).top;
    final isArabic = locale.languageCode == AppConstants.arabicLocale;

    Widget divider() => const Divider(height: 1, color: AppColors.grey200);

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
        children: [
          RushPageChrome(
            title: l10n.settings,
            subtitle: l10n.settingsSubtitle,
            unread: ref.watch(unreadNotificationsCountProvider),
          ),
          const SizedBox(height: 22),
          _Row(
            title: l10n.languageLabel,
            subtitle: isArabic ? l10n.arabicShort : l10n.englishShort,
            icon: Icons.language_rounded,
            onTap: () => context.push(RoutePaths.language),
          ),
          divider(),
          if (user != null) ...[
            _Row(
              title: l10n.pushNotifications,
              subtitle: l10n.pushNotificationsHint,
              trailing: Switch.adaptive(
                value: user.pushEnabled,
                activeTrackColor: AppColors.primary,
                onChanged: (v) =>
                    ref.read(profileActionsProvider).update(pushEnabled: v),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.privacySecurity.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
                color: AppColors.grey500,
              ),
            ),
            _Row(
              title: user.hasPassword ? l10n.changePassword : l10n.setPassword,
              icon: Icons.lock_outline_rounded,
              onTap: () => context.push(RoutePaths.changePassword),
            ),
            divider(),
            _Row(
              title: l10n.myWallet,
              icon: Icons.account_balance_wallet_outlined,
              onTap: () => context.push(RoutePaths.payments),
            ),
            divider(),
            _Row(
              title: l10n.loyaltyPoint,
              icon: Icons.workspace_premium_outlined,
              onTap: () => context.push(RoutePaths.loyalty),
            ),
            divider(),
            _Row(
              title: l10n.savedCards,
              icon: Icons.credit_card_rounded,
              onTap: () => context.push(RoutePaths.paymentMethods),
            ),
            divider(),
          ],
          _Row(
            title: l10n.privacyPolicy,
            icon: Icons.verified_user_outlined,
            onTap: () => context.push(RoutePaths.privacy),
          ),
          divider(),
          _Row(
            title: l10n.termsAndDisclaimer,
            icon: Icons.assignment_outlined,
            onTap: () => context.push(RoutePaths.terms),
          ),
          divider(),
          _Row(
            title: l10n.helpSupport,
            subtitle: l10n.helpSupportHint,
            icon: Icons.headset_mic_outlined,
            onTap: () => context.push(RoutePaths.support),
          ),
          divider(),
          _Row(
            title: l10n.menuAbout,
            icon: Icons.info_outline_rounded,
            onTap: () => context.push(RoutePaths.about),
          ),
          if (user != null) ...[
            divider(),
            _Row(
              title: l10n.signOut,
              icon: Icons.logout_rounded,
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
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: l10n.deleteAccount,
                    message: l10n.deleteAccountBody,
                    confirmLabel: l10n.delete,
                    cancelLabel: l10n.cancel,
                    destructive: true,
                  );
                  if (ok) {
                    await ref.read(authControllerProvider.notifier).signOut();
                  }
                },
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

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.grey900;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: color,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (icon != null)
              Icon(
                icon,
                size: 20,
                color: destructive ? AppColors.error : AppColors.grey700,
              ),
          ],
        ),
      ),
    );
  }
}
