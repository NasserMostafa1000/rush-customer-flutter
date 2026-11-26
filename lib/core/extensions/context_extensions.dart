import 'package:flutter/material.dart';

import '../helpers/formatters.dart';
import '../localization/generated/app_localizations.dart';

/// Convenience accessors on [BuildContext].
extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  AppLocalizations get l10n => AppLocalizations.of(this);

  String get languageCode => Localizations.localeOf(this).languageCode;
  bool get isArabic => languageCode == 'ar';

  /// Formats [amount] using the localized currency symbol.
  String money(double amount) => Formatters.money(amount, l10n.currencyAed);

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? colorScheme.error : null,
        ),
      );
  }
}
