import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifies the app when a signed-in request is rejected with 401.
///
/// The network layer stays free of auth and routing imports. [RushApp]
/// registers [onExpired] after startup.
class SessionExpiry {
  Future<void> Function()? onExpired;
  bool _notifying = false;

  void notify() {
    if (_notifying || onExpired == null) return;
    _notifying = true;
    scheduleMicrotask(() async {
      try {
        await onExpired?.call();
      } finally {
        _notifying = false;
      }
    });
  }
}

final sessionExpiryProvider = Provider<SessionExpiry>((ref) => SessionExpiry());
