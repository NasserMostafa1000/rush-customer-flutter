import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';

/// One money movement in the customer balance (goods collected for them,
/// payouts…). Positive = money in.
class WalletEntry {
  const WalletEntry({
    required this.amount,
    required this.createdAt,
    this.orderId,
  });

  final double amount;
  final DateTime? createdAt;
  final String? orderId;
}

class WalletSnapshot {
  const WalletSnapshot({required this.available, required this.entries});

  final double available;
  final List<WalletEntry> entries;
}

/// `GET /wallet`: balance + movements; null for guests and mock mode.
final walletProvider = FutureProvider.autoDispose<WalletSnapshot?>((ref) async {
  if (EnvConfig.useMock || !ref.watch(authControllerProvider).isAuthenticated) {
    return null;
  }
  final res = await ref.watch(dioProvider).get<Map<String, dynamic>>('/wallet');
  final body = res.data ?? const <String, dynamic>{};
  final wallet = Json.asMap(body['wallet']);
  return WalletSnapshot(
    available: Json.toDouble(wallet['available'] ?? wallet['balance']),
    entries: [
      for (final t in Json.asMapList(body['transactions']))
        WalletEntry(
          amount: (t['type'] == 'debit' ? -1 : 1) *
              Json.toDouble(t['amount']).abs(),
          createdAt: Json.toDate(t['created_at']),
          orderId: Json.toStringOrNull(t['order_id']),
        ),
    ],
  );
});
