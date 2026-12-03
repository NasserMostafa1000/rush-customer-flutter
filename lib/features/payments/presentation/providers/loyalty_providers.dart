import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../domain/entities/loyalty_history.dart';

/// Points history and reward progress; `null` for guests and mock mode.
final loyaltyHistoryProvider =
    FutureProvider.autoDispose<LoyaltyHistory?>((ref) async {
  if (EnvConfig.useMock || !ref.watch(authControllerProvider).isAuthenticated) {
    return null;
  }
  final res = await ref
      .watch(dioProvider)
      .get<Map<String, dynamic>>(ApiConstants.loyaltyHistory);
  return LoyaltyHistory.fromJson(res.data ?? const {});
});
