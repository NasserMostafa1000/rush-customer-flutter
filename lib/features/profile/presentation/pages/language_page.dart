import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_choice.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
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
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Expanded(
            child: FigmaHeaderPage(
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
              header: RushPageChrome(
                title: l10n.chooseYourLanguage,
                subtitle: l10n.chooseLanguageSubtitle,
              ),
              children: [
                _Option(
                  title: l10n.englishShort,
                  subtitle: l10n.englishDirectionHint,
                  selected: _code == AppConstants.englishLocale,
                  onTap: () =>
                      setState(() => _code = AppConstants.englishLocale),
                ),
                const SizedBox(height: 14),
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
            padding: EdgeInsets.fromLTRB(20, 8, 20, bottom + 56),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontFamilyFallback: ['Tajawal'],
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : Text(l10n.saveLanguage),
              ),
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
    // Figma choice (17:565): min 58, radius 10, selected #F5FAEE + #65A30D.
    return Material(
      color: selected ? const Color(0xFFF5FAEE) : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: selected
            ? const BorderSide(color: Color(0xFF65A30D), width: 1.5)
            : const BorderSide(color: Color(0xFFE5E7E2)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SvgPicture.asset(
                  selected
                      ? 'assets/figma/globe_selected.svg'
                      : 'assets/figma/globe.svg',
                  width: 22,
                  height: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: Color(0xFF171717),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF737373),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SvgPicture.asset(
                  selected
                      ? 'assets/figma/radio_on.svg'
                      : 'assets/figma/radio_off.svg',
                  width: 20,
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
