part of 'mock_orders_repository.dart';

extension _MockOrdersSeed on MockOrdersRepository {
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
          timeline: MockOrdersRepository._timeline(
            now.subtract(const Duration(minutes: 6)),
            0,
          ),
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
          driver: MockOrdersRepository._rider,
          transactionId: 'TXN-90418273',
          paidAt: now.subtract(const Duration(minutes: 14)),
          timeline: MockOrdersRepository._timeline(
            now.subtract(const Duration(minutes: 14)),
            3,
          ),
          canChangeDropoff: true,
          locationChangeKm: 1.8,
          pricingBreakdown: const LocationChangePricing(
            extraKm: 1.8,
            perKmRate: 8,
            locationChangeFee: 14.4,
            newSubtotal: 39.4,
            newTotal: 44.4,
          ),
          dropoffWaitStartedAt: now.subtract(const Duration(minutes: 2)),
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
            paymentMethod: delivered && h.$7 == 0
                ? PaymentMethod.cash
                : PaymentMethod.card,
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
                store:
                    h.$2 == ServiceKind.personalShopping ? 'Carrefour' : null,
                request: h.$2 == ServiceKind.personalShopping
                    ? 'Milk, bread and fresh vegetables'
                    : null,
                speed: DeliverySpeed.standard,
              ),
            ],
            createdAt: created,
            deliveredAt:
                delivered ? created.add(const Duration(minutes: 38)) : null,
            rating: h.$10,
            driver: delivered ? MockOrdersRepository._rider : null,
            cancellationReason: delivered ? null : 'Changed my mind',
            transactionId: 'TXN-${h.$1.substring(4)}',
            paidAt: created,
            timeline:
                MockOrdersRepository._timeline(created, delivered ? 4 : -1),
          ),
          startedAt: created,
          auto: false,
        ),
      );
    }
  }
}
