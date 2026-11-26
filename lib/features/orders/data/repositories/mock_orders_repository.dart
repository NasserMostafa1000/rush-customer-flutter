import 'dart:math' as math;

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../../shared/models/place.dart';
import '../../../addresses/data/datasources/places_catalog.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/repositories/orders_repository.dart';

class _MockEntry {
  _MockEntry(this.order, {required this.startedAt, required this.auto});

  DeliveryOrder order;
  final DateTime startedAt;

  /// Newly created orders advance through statuses automatically for demos.
  final bool auto;
}

/// In-memory [OrdersRepository] with a small simulated delivery lifecycle.
class MockOrdersRepository implements OrdersRepository {
  MockOrdersRepository() {
    _seed();
  }

  static const DriverInfo _rider = DriverInfo(
    id: 'DRV-AHM001',
    name: 'Ahmed Khan',
    phone: '+971501112233',
    vehicleModel: 'Honda PCX',
    vehicleColor: 'Black',
    plateNumber: 'A 45821',
    rating: 4.9,
  );

  final List<_MockEntry> _entries = [];
  final math.Random _rnd = math.Random();

  // Demo timeline (seconds since creation) for auto-advancing orders.
  static const int _assignAt = 8;
  static const int _pickupAt = 40;
  static const int _deliverAt = 130;

  void _seed() {
    final now = DateTime.now();

    OrderStop stop(
      Place from,
      Place to, {
      String? store,
      String? request,
      String? inside,
      VehicleType vehicle = VehicleType.motorcycle,
      DeliverySpeed speed = DeliverySpeed.rush,
    }) =>
        OrderStop(
          pickupAddress: from.address,
          dropoffAddress: to.address,
          pickupLat: from.latitude,
          pickupLng: from.longitude,
          dropoffLat: to.latitude,
          dropoffLng: to.longitude,
          senderName: 'Mohamed Ahmed',
          senderPhone: '+971501234567',
          receiverName: 'Sara Ali',
          receiverPhone: '+971559876543',
          storeName: store,
          shoppingRequest: request,
          insideThePackage: inside,
          packageSize: 'small',
          vehicle: vehicle,
          speed: speed,
          preference: DeliveryPreference.callOnArrival,
        );

    // Active — finding a rider (Figma card).
    _entries.add(
      _MockEntry(
        DeliveryOrder(
          id: 'RSH-10428',
          serviceId: ServiceKind.sendPackage.id,
          serviceName: 'Send a package',
          status: OrderStatus.awaitingDriver,
          paymentMethod: PaymentMethod.cash,
          payer: Payer.receiver,
          subtotal: 350,
          discount: 0,
          tip: 0,
          total: 350,
          distanceKm: 6.2,
          estimatedDeliveryMinutes: 25,
          stops: [
            stop(
              PlacesCatalog.marina,
              PlacesCatalog.businessBay,
              inside: 'Books',
            ),
          ],
          createdAt: now.subtract(const Duration(minutes: 6)),
          paidAt: now.subtract(const Duration(minutes: 6)),
          timeline: _timeline(now.subtract(const Duration(minutes: 6)), 0),
        ),
        startedAt: now,
        auto: false,
      ),
    );

    // Active — on the way (loops rider along the route).
    _entries.add(
      _MockEntry(
        DeliveryOrder(
          id: 'RSH-482913',
          serviceId: ServiceKind.sendPackage.id,
          serviceName: 'Send a package',
          status: OrderStatus.pickedUp,
          paymentMethod: PaymentMethod.card,
          payer: Payer.sender,
          subtotal: 25,
          discount: 0,
          tip: 5,
          total: 30,
          distanceKm: 9.4,
          estimatedDeliveryMinutes: 18,
          stops: [
            stop(
              PlacesCatalog.businessBay,
              PlacesCatalog.marina,
              inside: 'Documents',
            ),
          ],
          createdAt: now.subtract(const Duration(minutes: 14)),
          driver: _rider,
          transactionId: 'TXN-90418273',
          paidAt: now.subtract(const Duration(minutes: 14)),
          timeline: _timeline(now.subtract(const Duration(minutes: 14)), 3),
        ),
        startedAt: now,
        auto: false,
      ),
    );

    // History.
    final histories = [
      (
        'RSH-317204',
        ServiceKind.personalShopping,
        'Personal shopping',
        PlacesCatalog.dubaiMall,
        PlacesCatalog.downtown,
        36.0,
        3,
        const Duration(days: 2),
        OrderStatus.delivered,
        5,
      ),
      (
        'RSH-204551',
        ServiceKind.receivePackage,
        'Receive a package',
        PlacesCatalog.deira,
        PlacesCatalog.businessBay,
        25.0,
        0,
        const Duration(days: 6),
        OrderStatus.delivered,
        null,
      ),
      (
        'RSH-118332',
        ServiceKind.sendPackage,
        'Send a package',
        PlacesCatalog.jlt,
        PlacesCatalog.moe,
        15.0,
        0,
        const Duration(days: 11),
        OrderStatus.cancelled,
        null,
      ),
    ];
    for (final h in histories) {
      final created = now.subtract(h.$8);
      final delivered = h.$9 == OrderStatus.delivered;
      _entries.add(
        _MockEntry(
          DeliveryOrder(
            id: h.$1,
            serviceId: h.$2.id,
            serviceName: h.$3,
            status: h.$9,
            paymentMethod: delivered && h.$7 == 0 ? PaymentMethod.cash : PaymentMethod.card,
            payer: Payer.sender,
            subtotal: h.$6,
            discount: 0,
            tip: h.$7.toDouble(),
            total: h.$6 + h.$7,
            distanceKm: 7.2,
            estimatedDeliveryMinutes: 25,
            stops: [
              stop(
                h.$4,
                h.$5,
                store: h.$2 == ServiceKind.personalShopping ? 'Carrefour' : null,
                request: h.$2 == ServiceKind.personalShopping
                    ? 'Milk, bread and fresh vegetables'
                    : null,
                speed: DeliverySpeed.standard,
              ),
            ],
            createdAt: created,
            deliveredAt: delivered ? created.add(const Duration(minutes: 38)) : null,
            rating: h.$10,
            driver: delivered ? _rider : null,
            cancellationReason: delivered ? null : 'Changed my mind',
            transactionId: 'TXN-${h.$1.substring(4)}',
            paidAt: created,
            timeline: _timeline(created, delivered ? 4 : -1),
          ),
          startedAt: created,
          auto: false,
        ),
      );
    }
  }

  /// Builds a plausible timeline up to [step] (4 = delivered, -1 = cancelled).
  static List<TimelineEvent> _timeline(DateTime start, int step) {
    final events = <TimelineEvent>[
      TimelineEvent(status: OrderStatus.awaitingDriver, occurredAt: start),
    ];
    if (step < 0) {
      events.add(
        TimelineEvent(
          status: OrderStatus.cancelled,
          occurredAt: start.add(const Duration(minutes: 2)),
        ),
      );
      return events;
    }
    if (step >= 2) {
      events.add(
        TimelineEvent(
          status: OrderStatus.driverAssigned,
          occurredAt: start.add(const Duration(minutes: 2)),
        ),
      );
    }
    if (step >= 3) {
      events.add(
        TimelineEvent(
          status: OrderStatus.pickedUp,
          occurredAt: start.add(const Duration(minutes: 9)),
        ),
      );
    }
    if (step >= 4) {
      events.add(
        TimelineEvent(
          status: OrderStatus.delivered,
          occurredAt: start.add(const Duration(minutes: 38)),
        ),
      );
    }
    return events;
  }

  /// Applies the demo lifecycle to auto-advancing orders.
  DeliveryOrder _advance(_MockEntry e) {
    if (!e.auto || !e.order.status.isActive) return e.order;
    final t = DateTime.now().difference(e.startedAt).inSeconds;
    final target = t >= _deliverAt
        ? OrderStatus.delivered
        : t >= _pickupAt
            ? OrderStatus.pickedUp
            : t >= _assignAt
                ? OrderStatus.driverAssigned
                : OrderStatus.awaitingDriver;
    if (target == e.order.status) return e.order;

    final events = <TimelineEvent>[...e.order.timeline];
    void add(OrderStatus s, int atSec) {
      if (events.every((x) => x.status != s)) {
        events.add(
          TimelineEvent(
            status: s,
            occurredAt: e.startedAt.add(Duration(seconds: atSec)),
          ),
        );
      }
    }

    if (target.index >= OrderStatus.driverAssigned.index) {
      add(OrderStatus.driverAssigned, _assignAt);
    }
    if (target.index >= OrderStatus.pickedUp.index) {
      add(OrderStatus.pickedUp, _pickupAt);
    }
    if (target == OrderStatus.delivered) {
      add(OrderStatus.delivered, _deliverAt);
    }

    e.order = e.order.copyWith(
      status: target,
      driver: target == OrderStatus.awaitingDriver ? null : _rider,
      timeline: events,
      deliveredAt: target == OrderStatus.delivered
          ? e.startedAt.add(const Duration(seconds: _deliverAt))
          : null,
    );
    return e.order;
  }

  _MockEntry? _find(String id) {
    for (final e in _entries) {
      if (e.order.id == id) return e;
    }
    return null;
  }

  @override
  ResultFuture<List<DeliveryOrder>> list({
    OrderScope? scope,
    String? search,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final q = search?.trim().toLowerCase() ?? '';
    final orders = _entries.map(_advance).where((o) {
      final inScope = switch (scope) {
        OrderScope.active => o.status.isActive,
        OrderScope.history => !o.status.isActive,
        null => true,
      };
      if (!inScope) return false;
      if (q.isEmpty) return true;
      return o.id.toLowerCase().contains(q) ||
          o.stops.any(
            (s) =>
                s.pickupAddress.toLowerCase().contains(q) ||
                s.dropoffAddress.toLowerCase().contains(q) ||
                (s.storeName ?? '').toLowerCase().contains(q),
          );
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Right(orders);
  }

  @override
  ResultFuture<DeliveryOrder> get(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final e = _find(id);
    if (e == null) return const Left(ServerFailure(message: 'Order not found'));
    return Right(_advance(e));
  }

  @override
  ResultFuture<TrackingInfo> tracking(String id) async {
    final e = _find(id);
    if (e == null) return const Left(ServerFailure(message: 'Order not found'));
    final order = _advance(e);
    final stop = order.firstStop;

    double progress;
    double? lat;
    double? lng;
    int? eta = order.estimatedDeliveryMinutes ?? 20;

    if (order.status == OrderStatus.pickedUp) {
      if (e.auto) {
        final t = DateTime.now().difference(e.startedAt).inSeconds;
        progress = ((t - _pickupAt) / (_deliverAt - _pickupAt)).clamp(0.0, 1.0);
      } else {
        // Seeded order: loop the rider so the demo always has movement.
        final t = DateTime.now().difference(e.startedAt).inSeconds;
        progress = 0.25 + ((t % 240) / 240) * 0.6;
      }
      lat = GeoUtils.lerp(stop.pickupLat, stop.dropoffLat, progress);
      lng = GeoUtils.lerp(stop.pickupLng, stop.dropoffLng, progress);
      eta = math.max(1, ((1 - progress) * (order.estimatedDeliveryMinutes ?? 20)).round());
    } else if (order.status == OrderStatus.driverAssigned) {
      final t = DateTime.now().difference(e.startedAt).inSeconds;
      final p = ((t - _assignAt) / (_pickupAt - _assignAt)).clamp(0.0, 1.0);
      progress = 0;
      lat = GeoUtils.lerp(stop.pickupLat + 0.012, stop.pickupLat, p);
      lng = GeoUtils.lerp(stop.pickupLng - 0.012, stop.pickupLng, p);
      eta = math.max(1, ((1 - p) * 6).round() + (order.estimatedDeliveryMinutes ?? 15));
    } else if (order.status == OrderStatus.delivered) {
      progress = 1;
      lat = stop.dropoffLat;
      lng = stop.dropoffLng;
      eta = 0;
    } else {
      progress = 0;
      eta = null;
    }

    return Right(
      TrackingInfo(
        orderId: id,
        status: order.status,
        driver: order.driver,
        riderLat: lat,
        riderLng: lng,
        etaMinutes: eta,
        progress: progress,
      ),
    );
  }

  @override
  ResultFuture<DeliveryOrder> create(CreateOrderRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final id = 'RSH-${100000 + _rnd.nextInt(899999)}';
    final now = DateTime.now();
    final order = DeliveryOrder(
      id: id,
      serviceId: request.serviceId,
      serviceName: request.serviceName,
      status: OrderStatus.awaitingDriver,
      paymentMethod: request.paymentMethod,
      payer: request.payer,
      subtotal: request.subtotal,
      discount: request.discount,
      tip: request.tip,
      total: request.total,
      distanceKm: request.distanceKm,
      estimatedPickupMinutes: request.estimatedPickupMinutes ?? 8,
      estimatedDeliveryMinutes: request.estimatedDeliveryMinutes ?? 25,
      scheduledAt: request.scheduledAt,
      stops: request.stops,
      createdAt: now,
      promoCode: request.promoCode,
      transactionId: 'TXN-${10000000 + _rnd.nextInt(89999999)}',
      paidAt: request.paymentMethod == PaymentMethod.card ? now : null,
      timeline: [
        TimelineEvent(status: OrderStatus.awaitingDriver, occurredAt: now),
      ],
    );
    _entries.add(_MockEntry(order, startedAt: now, auto: true));
    return Right(order);
  }

  @override
  ResultFuture<DeliveryOrder> cancel(String id, String reason) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final e = _find(id);
    if (e == null) return const Left(ServerFailure(message: 'Order not found'));
    final current = _advance(e);
    if (!current.canCancel) {
      return const Left(
        ServerFailure(message: 'This order can no longer be cancelled.'),
      );
    }
    e.order = current.copyWith(
      status: OrderStatus.cancelled,
      cancellationReason: reason,
      timeline: [
        ...current.timeline,
        TimelineEvent(status: OrderStatus.cancelled, occurredAt: DateTime.now()),
      ],
    );
    return Right(e.order);
  }

  @override
  ResultFuture<DeliveryOrder> rate(String id, int rating, String? comment) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final e = _find(id);
    if (e == null) return const Left(ServerFailure(message: 'Order not found'));
    e.order = _advance(e).copyWith(rating: rating, ratingComment: comment);
    return Right(e.order);
  }
}
