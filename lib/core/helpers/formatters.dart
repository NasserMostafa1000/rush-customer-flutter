import 'package:intl/intl.dart';

/// Display formatting helpers (currency, dates, distance).
abstract final class Formatters {
  /// `AED 25.00` / `د.إ 25.00` — [symbol] comes from l10n (`currencyAed`).
  static String money(double amount, String symbol) {
    final value = amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return '$symbol $value';
  }

  static String km(double km) => km.toStringAsFixed(1);

  static String date(DateTime date, String locale) =>
      DateFormat.yMMMd(locale).format(date.toLocal());

  static String dateTime(DateTime date, String locale) =>
      DateFormat.yMMMd(locale).add_jm().format(date.toLocal());

  static String time(DateTime date, String locale) =>
      DateFormat.jm(locale).format(date.toLocal());

  /// Short relative label: `5m`, `2h`, or the date.
  static String relative(DateTime date, String locale) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return '•';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return DateFormat.MMMd(locale).format(date.toLocal());
  }

  /// Normalises a UAE mobile number to `+971XXXXXXXXX`.
  static String uaePhone(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('971')) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return '+971$digits';
  }

  static bool isValidUaeMobile(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('971')) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return RegExp(r'^5\d{8}$').hasMatch(digits);
  }
}
