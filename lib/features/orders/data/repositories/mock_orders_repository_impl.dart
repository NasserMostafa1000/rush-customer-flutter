part of 'mock_orders_repository.dart';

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
      eta = math.max(
        1,
        ((1 - progress) * (order.estimatedDeliveryMinutes ?? 20)).round(),
      );
    } else if (order.status == OrderStatus.driverAssigned) {
      final t = DateTime.now().difference(e.startedAt).inSeconds;
      final p = ((t - _assignAt) / (_pickupAt - _assignAt)).clamp(0.0, 1.0);
      progress = 0;
      lat = GeoUtils.lerp(stop.pickupLat + 0.012, stop.pickupLat, p);
      lng = GeoUtils.lerp(stop.pickupLng - 0.012, stop.pickupLng, p);
      eta = math.max(
        1,
        ((1 - p) * 6).round() + (order.estimatedDeliveryMinutes ?? 15),
      );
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
        TimelineEvent(
          status: OrderStatus.cancelled,
          occurredAt: DateTime.now(),
        ),
      ],
    );
    return Right(e.order);
  }

  @override
  ResultFuture<DeliveryOrder> rate(
    String id,
    int rating,
    String? comment,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final e = _find(id);
    if (e == null) return const Left(ServerFailure(message: 'Order not found'));
    e.order = _advance(e).copyWith(rating: rating, ratingComment: comment);
    return Right(e.order);
  }

  @override
  ResultFuture<ChangeDropoffResult> changeDropoff(
    String id,
    ChangeDropoffRequest request,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final entry = _find(id);
    if (entry == null) {
      return const Left(ServerFailure(message: 'Order not found'));
    }
    final order = _advance(entry);
    if (!order.canChangeDropoff) {
      return const Left(
        ServerFailure(message: 'Drop-off cannot be changed for this order.'),
      );
    }

    final fee = order.pricingBreakdown?.locationChangeFee ??
        order.locationChangeFee ??
        12.0;
    final newSubtotal = order.subtotal + fee;
    final newTotal = order.total + fee;
    final stops = [
      for (var i = 0; i < order.stops.length; i++)
        if (i == order.stops.length - 1)
          OrderStop(
            id: order.stops[i].id,
            pickupAddress: order.stops[i].pickupAddress,
            dropoffAddress:
                request.dropoffAddress ?? order.stops[i].dropoffAddress,
            pickupLat: order.stops[i].pickupLat,
            pickupLng: order.stops[i].pickupLng,
            dropoffLat: request.dropoffLatitude,
            dropoffLng: request.dropoffLongitude,
            senderName: order.stops[i].senderName,
            senderPhone: order.stops[i].senderPhone,
            receiverName: order.stops[i].receiverName,
            receiverPhone: order.stops[i].receiverPhone,
            storeName: order.stops[i].storeName,
            shoppingRequest: order.stops[i].shoppingRequest,
            isAlreadyPaid: order.stops[i].isAlreadyPaid,
            expectedOrderValue: order.stops[i].expectedOrderValue,
            packageSize: order.stops[i].packageSize,
            insideThePackage: order.stops[i].insideThePackage,
            pickupNotes: order.stops[i].pickupNotes,
            dropoffNotes:
                request.dropoffNotes ?? order.stops[i].dropoffNotes,
            pickupBuildingName: order.stops[i].pickupBuildingName,
            pickupApartmentNumber: order.stops[i].pickupApartmentNumber,
            dropoffBuildingName: request.dropoffBuildingName ??
                order.stops[i].dropoffBuildingName,
            dropoffApartmentNumber: request.dropoffApartmentNumber ??
                order.stops[i].dropoffApartmentNumber,
            pickupArrivedAt: order.stops[i].pickupArrivedAt,
            dropoffArrivedAt: order.stops[i].dropoffArrivedAt,
            vehicle: order.stops[i].vehicle,
            speed: order.stops[i].speed,
            preference: order.stops[i].preference,
          )
        else
          order.stops[i],
    ];

    entry.order = order.copyWith(
      stops: stops,
      subtotal: newSubtotal,
      total: newTotal,
      canChangeDropoff: false,
      pricingBreakdown: null,
      locationChangeFee: fee,
      locationChangeKm: order.locationChangeKm ?? 1.5,
    );

    return Right(
      (
        order: entry.order,
        locationChange: LocationChangePricing(
          extraKm: order.locationChangeKm ?? 1.5,
          perKmRate: 8,
          locationChangeFee: fee,
          newSubtotal: newSubtotal,
          newTotal: newTotal,
        ),
      ),
    );
  }
}
