import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/route_paths.dart';
import '../../core/theme/app_colors.dart';

/// Figma terms box: #F8FBF6, radius 12, 20px checkbox, 14 w500 text.
/// "Terms of Service", "Disclaimer" and "Privacy Policy" (EN/AR) are bold
/// green links that open the matching legal page.
class FigmaTermsBox extends StatelessWidget {
  const FigmaTermsBox({
    super.key,
    required this.checked,
    required this.text,
    required this.onChanged,
  });

  final bool checked;
  final String text;
  final ValueChanged<bool> onChanged;

  static const _links = <String, String>{
    'Terms of Service': RoutePaths.terms,
    'Disclaimer': RoutePaths.terms,
    'Privacy Policy': RoutePaths.privacy,
    'شروط الخدمة': RoutePaths.terms,
    'إخلاء المسؤولية': RoutePaths.terms,
    'سياسة الخصوصية': RoutePaths.privacy,
  };

  static const _base = TextStyle(
    color: Color(0xFF171717),
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  List<InlineSpan> _spans(BuildContext context) {
    final re = RegExp(_links.keys.map(RegExp.escape).join('|'));
    final out = <InlineSpan>[];
    var i = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > i) out.add(TextSpan(text: text.substring(i, m.start)));
      final word = m.group(0)!;
      out.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(_links[word]!),
            child: Text(
              word,
              style: _base.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
      i = m.end;
    }
    if (i < text.length) out.add(TextSpan(text: text.substring(i)));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FBF6),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(!checked),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: checked
                    ? SvgPicture.asset(
                        'assets/figma/checkbox_on.svg',
                        width: 20,
                        height: 20,
                      )
                    : Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(4),
                          border:
                              Border.all(color: AppColors.primary, width: 1.5),
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text.rich(
                  TextSpan(children: _spans(context)),
                  style: _base,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
