import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../providers/language_actions.dart';

/// Choose your language (EN · Preferences · Language). Applied on save.
class LanguagePage extends ConsumerStatefulWidget {
  const LanguagePage({super.key});

  @override
  ConsumerState<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends ConsumerState<LanguagePage> {
  late String _code = ref.read(localeProvider).languageCode;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    await changeAppLanguage(ref, _code);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 20),
              children: [
                RushPageChrome(
                  title: l10n.chooseYourLanguage,
                  subtitle: l10n.chooseLanguageSubtitle,
                  unread: ref.watch(unreadNotificationsCountProvider),
                ),
                const SizedBox(height: 26),
                _Option(
                  title: l10n.englishShort,
                  subtitle: l10n.englishDirectionHint,
                  selected: _code == AppConstants.englishLocale,
                  onTap: () =>
                      setState(() => _code = AppConstants.englishLocale),
                ),
                const SizedBox(height: 10),
                _Option(
                  title: l10n.arabicShort,
                  subtitle: l10n.arabicDirectionHint,
                  selected: _code == AppConstants.arabicLocale,
                  onTap: () =>
                      setState(() => _code = AppConstants.arabicLocale),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, bottom + 16),
            child: PrimaryButton(
              label: l10n.saveLanguage,
              loading: _saving,
              onPressed: _save,
            ),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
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
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.grey200,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.language_rounded,
                size: 20,
                color: selected ? AppColors.primary : AppColors.grey700,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.grey900,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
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
    );
  }
}
