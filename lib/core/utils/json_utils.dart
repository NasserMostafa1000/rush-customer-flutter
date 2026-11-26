/// Tolerant JSON readers (Laravel returns many numerics as strings).
abstract final class Json {
  static double toDouble(Object? v, [double fallback = 0]) {
    if (v == null) return fallback;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? fallback;
  }

  static double? toDoubleOrNull(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  static int toInt(Object? v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }

  static int? toIntOrNull(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static DateTime? toDate(Object? v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }

  static String? toStringOrNull(Object? v) => v?.toString();

  static Map<String, dynamic> asMap(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

  static List<Map<String, dynamic>> asMapList(Object? v) => v is List
      ? v.whereType<Map<dynamic, dynamic>>()
          .map(Map<String, dynamic>.from)
          .toList()
      : <Map<String, dynamic>>[];
}
