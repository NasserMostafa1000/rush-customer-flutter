import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush/core/errors/failures.dart';
import 'package:rush/core/utils/typedefs.dart';
import 'package:rush/features/orders/data/models/order_model.dart';
import 'package:rush/features/orders/domain/entities/delivery_order.dart';
import 'package:rush/features/orders/domain/repositories/orders_repository.dart';
import 'package:rush/features/orders/presentation/providers/orders_providers.dart';

Map<String, dynamic> _stop(String type, int i, int total, String name, bool done) => {
      'type': type,
      'index': i,
      'total': total,
      'name': name,
      'address': 'Street',
      'latitude': '25.1',
      'longitude': '55.2',
      'done': done,
    };

/// Fails once (no internet), then answers.
class _FlakyOrders extends Fake implements OrdersRepository {
  int calls = 0;

  @override
  ResultFuture<TrackingInfo> tracking(String id) async {
    calls++;
    if (calls == 1) return const Left(NetworkFailure());
    return Right(
      OrderModel.trackingFromJson({'order_id': id, 'status': 'delivered'}),
    );
  }
}

void main() {
  test('tracking says which stop the driver is heading to', () {
    final info = OrderModel.trackingFromJson({
      'order_id': 'RSH-1',
      'status': 'picked_up',
      'driver': {'id': 'x', 'name': 'Ali', 'phone': '971500000000'},
      'driver_location': {'latitude': '25.1052345', 'longitude': '55.2051234'},
      'stops': [
        _stop('pickup', 1, 1, 'Store', true),
        _stop('dropoff', 1, 2, 'Sara', true),
        _stop('dropoff', 2, 2, 'Omar', false),
      ],
      'next_stop': _stop('dropoff', 2, 2, 'Omar', false),
    });

    expect(info.driver!.name, 'Ali');
    expect(info.riderLat, 25.1052345);
    expect(info.nextStop!.index, 2);
    expect(info.nextStop, info.stops.last);
  });

  testWidgets('tracking keeps going after a lost connection', (tester) async {
    final repo = _FlakyOrders();
    final container = ProviderContainer(
      overrides: [ordersRepositoryProvider.overrideWithValue(repo)],
    );
    final sub = container.listen(trackingProvider('RSH-1'), (_, __) {});

    await tester.pump();
    expect(sub.read().hasError, isFalse);
    await tester.pump(const Duration(seconds: 9));
    await tester.pump();
    expect(sub.read().value?.status, OrderStatus.delivered);
    expect(repo.calls, 2);
    container.dispose();
  });
}
