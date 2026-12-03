import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'memory_cache.dart';

final memoryCacheProvider = Provider<MemoryCache>((ref) {
  return MemoryCache();
});
