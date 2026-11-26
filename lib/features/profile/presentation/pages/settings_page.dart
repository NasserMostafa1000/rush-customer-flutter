import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../providers/profile_providers.dart';

/// Language, theme, push notifications, delete account and logout.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final user = ref.watch(currentUserProvider);

    Widget section(String title, Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.titleSmall),
              const SizedBox(height: 10),
              child,
            ],
          ),
        );

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.settings),
            Text(
              l10n.settingsSubtitle,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.grey500,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFF7F7F5),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          section(
            l10n.chooseYourLanguage,
            Column(
              children: [
                _LanguageCard(
                  title: l10n.english,
                  subtitle: l10n.englishDirectionHint,
                  selected: locale.languageCode == AppConstants.englishLocale,
                  onTap: () {
                    ref
                        .read(localeProvider.notifier)
                        .setLanguageCode(AppConstants.englishLocale);
                    if (user != null) {
                      ref
                          .read(profileActionsProvider)
                          .update(language: AppConstants.englishLocale)
                          .catchError((_) {});
                    }
                  },
                ),
                const SizedBox(height: 10),
                _LanguageCard(
                  title: l10n.arabic,
                  subtitle: l10n.arabicDirectionHint,
                  selected: locale.languageCode == AppConstants.arabicLocale,
                  onTap: () {
                    ref
                        .read(localeProvider.notifier)
                        .setLanguageCode(AppConstants.arabicLocale);
                    if (user != null) {
                      ref
                          .read(profileActionsProvider)
                          .update(language: AppConstants.arabicLocale)
                          .catchError((_) {});
                    }
                  },
                ),
              ],
            ),
          ),
          section(
            l10n.themeLabel,
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
              ],
              selected: {themeMode},
              onSelectionChanged: (s) =>
                  ref.read(themeModeProvider.notifier).setThemeMode(s.first),
            ),
          ),
          if (user != null) ...[
            RushCard(
              radius: 16,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SwitchListTile.adaptive(
                value: user.pushEnabled,
                onChanged: (v) =>
                    ref.read(profileActionsProvider).update(pushEnabled: v),
                title: Text(l10n.pushNotifications, style: context.textTheme.titleSmall),
              ),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: l10n.logout,
              icon: Icons.logout_rounded,
              variant: RushButtonVariant.outlined,
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: l10n.logoutConfirm,
                  confirmLabel: l10n.logout,
                  cancelLabel: l10n.cancel,
                  destructive: true,
                );
                if (ok) await ref.read(authControllerProvider.notifier).signOut();
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: l10n.deleteAccount,
                  message: l10n.deleteAccountBody,
                  confirmLabel: l10n.delete,
                  cancelLabel: l10n.cancel,
                  destructive: true,
                );
                if (ok) await ref.read(authControllerProvider.notifier).signOut();
              },
              child: Text(
                l10n.deleteAccount,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ],
          const SizedBox(height: 12),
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

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.grey200,
              width: selected ? 1.6 : 1,
            ),
            color: selected ? AppColors.primarySoft : AppColors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(
                  Icons.public_rounded,
                  color: selected ? AppColors.primaryDeep : AppColors.grey800,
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
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : AppColors.grey300,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
