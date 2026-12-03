/// Process-local TTL cache for hot catalog / entity payloads.
class MemoryCache {
  MemoryCache({this.defaultTtl = const Duration(minutes: 5)});

  final Duration defaultTtl;
  final Map<String, _Entry> _entries = {};

  T? get<T>(String key) {
    final entry = _entries[key];
    if (entry == null) return null;
    if (entry.expiresAt.isBefore(DateTime.now())) {
      _entries.remove(key);
      return null;
    }
    return entry.value as T?;
  }

  void put(String key, Object? value, {Duration? ttl}) {
    _entries[key] = _Entry(
      value: value,
      expiresAt: DateTime.now().add(ttl ?? defaultTtl),
    );
  }

  void forget(String key) => _entries.remove(key);

  void forgetWhere(bool Function(String key) test) {
    _entries.removeWhere((key, _) => test(key));
  }

  void clear() => _entries.clear();

  /// Replace one map item in a cached list by [idField], or prepend if missing.
  void upsertListItem(
    String key,
    Object id,
    Map<String, dynamic> item, {
    String idField = 'id',
    bool prependIfMissing = false,
    Duration? ttl,
  }) {
    final list = get<List<dynamic>>(key);
    if (list == null) return;

    final next = List<Map<String, dynamic>>.from(
      list.map((e) => Map<String, dynamic>.from(e as Map)),
    );
    final index = next.indexWhere((e) => e[idField] == id);
    if (index >= 0) {
      next[index] = item;
    } else if (prependIfMissing) {
      next.insert(0, item);
    } else {
      next.add(item);
    }
    put(key, next, ttl: ttl);
  }
}

class _Entry {
  _Entry({required this.value, required this.expiresAt});

  final Object? value;
  final DateTime expiresAt;
}
