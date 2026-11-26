import 'dart:async';

import '../../core/constants/app_constants.dart';

/// Simple debounce helper for search fields / rapid user input.
mixin DebounceMixin {
  Timer? _debounceTimer;

  void debounce(
    void Function() action, {
    Duration duration = AppConstants.searchDebounce,
  }) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(duration, action);
  }

  void cancelDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }
}
