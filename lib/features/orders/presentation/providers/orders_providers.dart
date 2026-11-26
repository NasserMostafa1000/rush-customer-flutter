import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/mock_orders_repository.dart';
import '../../data/repositories/orders_repository_impl.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/repositories/orders_repository.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  if (EnvConfig.useMock) return MockOrdersRepository();
  return OrdersRepositoryImpl(ref.watch(dioProvider));
});

/// Query for the orders list: scope + free-text search.
typedef OrdersQuery = ({OrderScope scope, String search});

final ordersListProvider = FutureProvider.autoDispose
    .family<List<DeliveryOrder>, OrdersQuery>((ref, query) async {
  if (!ref.watch(authControllerProvider).isAuthenticated) return [];
  final result = await ref
      .watch(ordersRepositoryProvider)
      .list(scope: query.scope, search: query.search);
  return result.getOrThrow();
});

/// Active orders (home banner + badges).
final activeOrdersProvider = FutureProvider.autoDispose<List<DeliveryOrder>>(
  (ref) => ref.watch(
    ordersListProvider((scope: OrderScope.active, search: '')).future,
  ),
);

final orderProvider =
    FutureProvider.autoDispose.family<DeliveryOrder, String>((ref, id) async {
  final result = await ref.watch(ordersRepositoryProvider).get(id);
  return result.getOrThrow();
});

/// Polls tracking every few seconds while a tracking screen is open.
final trackingProvider =
    StreamProvider.autoDispose.family<TrackingInfo, String>((ref, id) async* {
  final repo = ref.watch(ordersRepositoryProvider);
  while (true) {
    final result = await repo.tracking(id);
    yield result.getOrThrow();
    await Future<void>.delayed(const Duration(seconds: 4));
  }
});

/// Actions that mutate orders and refresh dependent providers.
class OrderActions {
  const OrderActions(this._ref);

  final Ref _ref;

  OrdersRepository get _repo => _ref.read(ordersRepositoryProvider);

  void _refresh(String? id) {
    _ref.invalidate(ordersListProvider);
    _ref.invalidate(activeOrdersProvider);
    if (id != null) _ref.invalidate(orderProvider(id));
  }

  Future<DeliveryOrder> create(CreateOrderRequest request) async {
    final order = (await _repo.create(request)).getOrThrow();
    _refresh(null);
    return order;
  }

  Future<DeliveryOrder> cancel(String id, String reason) async {
    final order = (await _repo.cancel(id, reason)).getOrThrow();
    _refresh(id);
    return order;
  }

  Future<DeliveryOrder> rate(String id, int rating, String? comment) async {
    final order = (await _repo.rate(id, rating, comment)).getOrThrow();
    _refresh(id);
    return order;
  }
}

final orderActionsProvider = Provider<OrderActions>(OrderActions.new);
