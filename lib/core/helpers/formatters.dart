import 'package:flutter/services.dart';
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

  /// 1765 → 1,765.
  static String number(int n) => n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );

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

/// UAE mobile input after a fixed `+971`: digits only, must start with 5,
/// at most 9 digits. Pasted `+971…` / `05…` numbers are trimmed to fit.
class UaeMobileInputFormatter extends TextInputFormatter {
  const UaeMobileInputFormatter();

  static String localDigits(String input) {
    var d = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('00971')) d = d.substring(5);
    if (d.startsWith('971')) d = d.substring(3);
    while (d.startsWith('0')) {
      d = d.substring(1);
    }
    if (d.isNotEmpty && !d.startsWith('5')) return '';
    return d.length > 9 ? d.substring(0, 9) : d;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = localDigits(newValue.text);
    if (newValue.text.isNotEmpty && digits.isEmpty) return oldValue;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
