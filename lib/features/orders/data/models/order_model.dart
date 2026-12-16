import '../../../../core/utils/json_utils.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/location_change.dart';
import '../../domain/entities/trip_stop.dart';

/// JSON mapping for orders (Rush-Backend `OrderService::present`).
abstract final class OrderModel {
  static DeliveryOrder fromJson(Map<String, dynamic> j) {
    final receipt = Json.asMap(j['receipt']);
    final details = Json.asMapList(j['details']).map(_stopFromJson).toList();
    final driverJson = j['driver'];

    return DeliveryOrder(
      id: (j['id'] ?? '').toString(),
      serviceId: Json.toInt(j['service_id'], 1),
      serviceName: (j['service_name'] ?? '').toString(),
      status: _parseStatus(j),
      paymentMethod: j['payment_method'] == 'cash'
          ? PaymentMethod.cash
          : PaymentMethod.card,
      payer: j['payer'] == 'receiver' ? Payer.receiver : Payer.sender,
      subtotal: Json.toDouble(j['subtotal']),
      discount: Json.toDouble(j['discount_amount']) +
          Json.toDouble(j['loyalty_discount_amount']),
      tip: Json.toDouble(j['tip_amount']),
      total: Json.toDouble(j['total']),
      stops: details,
      createdAt:
          Json.toDate(j['ordered_at'] ?? j['created_at']) ?? DateTime.now(),
      distanceKm: Json.toDoubleOrNull(j['distance_km']),
      estimatedPickupMinutes: Json.toIntOrNull(j['estimated_pickup_minutes']),
      estimatedDeliveryMinutes:
          Json.toIntOrNull(j['estimated_delivery_minutes']),
      scheduledAt: Json.toDate(j['scheduled_pickup_at']),
      deliveredAt: Json.toDate(j['delivered_at']),
      rating: Json.toIntOrNull(j['rating']),
      ratingComment: Json.toStringOrNull(j['rating_comment']),
      cancellationReason: Json.toStringOrNull(j['cancellation_reason']),
      driver: driverJson is Map ? driverFromJson(Json.asMap(driverJson)) : null,
      timeline: Json.asMapList(j['timeline'])
          .map(
            (e) => TimelineEvent(
              status: OrderStatus.fromCode(e['status']?.toString()),
              occurredAt: Json.toDate(e['occurred_at']) ?? DateTime.now(),
              note: Json.toStringOrNull(e['note']),
            ),
          )
          .toList(),
      promoCode: Json.toStringOrNull(j['promo_code']),
      transactionId: Json.toStringOrNull(receipt['transaction_id']),
      paidAt: Json.toDate(receipt['paid_at']),
      canChangeDropoff: j['can_change_dropoff'] == true,
      serverCanCancel: j['can_cancel'] is bool ? j['can_cancel'] as bool : null,
      pricingBreakdown: _pricingBreakdown(j['pricing_breakdown']),
      locationChangeFee: Json.toDoubleOrNull(j['location_change_fee']),
      locationChangeKm: Json.toDoubleOrNull(j['location_change_km']),
      dropoffWaitStartedAt: Json.toDate(j['dropoff_wait_started_at']),
      nextStop: j['next_stop'] is Map
          ? _tripStopFromJson(Json.asMap(j['next_stop']))
          : null,
    );
  }

  static LocationChangePricing? _pricingBreakdown(Object? raw) {
    if (raw == null) return null;
    final map = raw is Map<String, dynamic> ? raw : Json.asMap(raw);
    if (map.isEmpty) return null;
    return LocationChangePricing.fromJson(map);
  }

  static DriverInfo driverFromJson(Map<String, dynamic> j) {
    final vehicle = Json.asMap(j['vehicle']);
    return DriverInfo(
      id: (j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      phone: (j['phone'] ?? '').toString(),
      photoUrl: Json.toStringOrNull(j['profile_image_url']),
      vehicle: vehicle['transportation'] == 'car'
          ? VehicleType.car
          : VehicleType.motorcycle,
      vehicleModel: Json.toStringOrNull(vehicle['model']),
      vehicleColor: Json.toStringOrNull(vehicle['color']),
      plateNumber: Json.toStringOrNull(vehicle['plate_number']),
      rating: Json.toDoubleOrNull(j['rating']),
      ratingsCount: Json.toIntOrNull(j['ratings_count']) ?? 0,
    );
  }

  static OrderStatus _parseStatus(Map<String, dynamic> j) {
    final raw = j['status'];
    if (raw is Map) {
      final nestedCode = raw['code']?.toString();
      if (nestedCode != null && nestedCode.trim().isNotEmpty) {
        return OrderStatus.fromCode(nestedCode);
      }
      return OrderStatus.fromStatusId(Json.toIntOrNull(raw['id']));
    }
    final code = raw?.toString();
    if (code != null &&
        code.trim().isNotEmpty &&
        OrderStatus.values.any((s) => s.code == code.trim().toLowerCase())) {
      return OrderStatus.fromCode(code);
    }
    // Prefer numeric id when code is missing/ambiguous (avoids wrong badges).
    final id = Json.toIntOrNull(j['status_id']);
    if (id != null) return OrderStatus.fromStatusId(id);
    return OrderStatus.fromCode(code);
  }

  static TrackingInfo trackingFromJson(Map<String, dynamic> j) {
    final loc = Json.asMap(j['driver_location']);
    final driver = j['driver'];
    final status = _parseStatus(j);
    return TrackingInfo(
      orderId: (j['order_id'] ?? '').toString(),
      status: status,
      driver: driver is Map ? driverFromJson(Json.asMap(driver)) : null,
      riderLat: Json.toDoubleOrNull(loc['latitude']),
      riderLng: Json.toDoubleOrNull(loc['longitude']),
      etaMinutes: Json.toIntOrNull(j['estimated_delivery_minutes']),
      stops: Json.asMapList(j['stops']).map(_tripStopFromJson).toList(),
      nextStop: j['next_stop'] is Map
          ? _tripStopFromJson(Json.asMap(j['next_stop']))
          : null,
      queue: j['queue'] is Map
          ? QueueInfo(
              position: Json.toInt(Json.asMap(j['queue'])['position'], 2),
              ahead: Json.toInt(Json.asMap(j['queue'])['ahead'], 1),
              startsInMinutes:
                  Json.toInt(Json.asMap(j['queue'])['starts_in_minutes'], 0),
            )
          : null,
      progress: switch (status) {
        OrderStatus.delivered => 1,
        OrderStatus.pickedUp => 0.55,
        OrderStatus.driverAssigned => 0.15,
        _ => 0,
      },
    );
  }

  static TripStop _tripStopFromJson(Map<String, dynamic> j) => TripStop(
        isPickup: j['type'] == 'pickup',
        index: Json.toInt(j['index'], 1),
        total: Json.toInt(j['total'], 1),
        name: (j['name'] ?? '').toString(),
        address: (j['address'] ?? '').toString(),
        lat: Json.toDouble(j['latitude']),
        lng: Json.toDouble(j['longitude']),
        done: j['done'] == true,
        doneAt: Json.toDate(j['done_at']),
      );

  static OrderStop _stopFromJson(Map<String, dynamic> d) {
    final pref = d['delivery_preference']?.toString();
    return OrderStop(
      id: d['id'] == null ? null : (d['id']).toString(),
      pickupAddress: (d['pickup_address'] ?? '').toString(),
      dropoffAddress: (d['dropoff_address'] ?? '').toString(),
      pickupLat: Json.toDouble(d['pickup_latitude']),
      pickupLng: Json.toDouble(d['pickup_longitude']),
      dropoffLat: Json.toDouble(d['dropoff_latitude']),
      dropoffLng: Json.toDouble(d['dropoff_longitude']),
      senderName: (d['sender_name'] ?? '').toString(),
      senderPhone: (d['sender_phone'] ?? '').toString(),
      receiverName: (d['receiver_name'] ?? '').toString(),
      receiverPhone: (d['receiver_phone'] ?? '').toString(),
      storeName: Json.toStringOrNull(d['store_name']),
      shoppingRequest: Json.toStringOrNull(d['shopping_request']),
      isAlreadyPaid: d['is_already_paid'] == true || d['is_already_paid'] == 1,
      expectedOrderValue: Json.toDoubleOrNull(d['expected_order_value']),
      packageSize: Json.toStringOrNull(d['package_size']),
      insideThePackage: Json.toStringOrNull(d['inside_the_package']),
      pickupNotes: Json.toStringOrNull(d['pickup_notes']),
      dropoffNotes: Json.toStringOrNull(d['dropoff_notes']),
      pickupBuildingName: Json.toStringOrNull(d['pickup_building_name']),
      pickupApartmentNumber: Json.toStringOrNull(d['pickup_apartment_number']),
      pickupPlaceType: Json.toStringOrNull(d['pickup_place_type']),
      dropoffPlaceType: Json.toStringOrNull(d['dropoff_place_type']),
      dropoffBuildingName: Json.toStringOrNull(d['dropoff_building_name']),
      dropoffApartmentNumber:
          Json.toStringOrNull(d['dropoff_apartment_number']),
      pickupArrivedAt: Json.toDate(d['pickup_arrived_at']),
      dropoffArrivedAt: Json.toDate(d['dropoff_arrived_at']),
      vehicle: d['transportation'] == 'car'
          ? VehicleType.car
          : VehicleType.motorcycle,
      speed: d['delivery_speed'] == 'rush'
          ? DeliverySpeed.rush
          : DeliverySpeed.standard,
      preference: _preferenceFromCode(pref),
    );
  }

  static DeliveryPreference? _preferenceFromCode(String? code) {
    for (final p in DeliveryPreference.values) {
      if (p.code == code) return p;
    }
    return null;
  }

  /// Body for `POST /orders`.
  static Map<String, dynamic> requestToJson(CreateOrderRequest r) {
    return {
      'service': r.serviceId,
      'subtotal': r.subtotal,
      'base_fee': r.baseFee,
      'rush_fee': r.rushFee,
      'total': r.total,
      'tip_amount': r.tip,
      'payment_method': r.paymentMethod.name,
      if (r.savedCardId != null) 'saved_card_id': r.savedCardId,
      'payer': r.payer.name,
      'pickup_timing': r.scheduledAt == null ? 'asap' : 'scheduled',
      if (r.scheduledAt != null)
        'scheduled_pickup_at': r.scheduledAt!.toUtc().toIso8601String(),
      if (r.distanceKm != null) 'distance_km': r.distanceKm,
      if (r.promoCode != null && r.promoCode!.isNotEmpty)
        'promo_code': r.promoCode,
      if (r.loyaltyPointsToRedeem > 0)
        'loyalty_points_to_redeem': r.loyaltyPointsToRedeem,
      if (r.estimatedPickupMinutes != null)
        'estimated_pickup_minutes': r.estimatedPickupMinutes,
      if (r.estimatedDeliveryMinutes != null)
        'estimated_delivery_minutes': r.estimatedDeliveryMinutes,
      'details': r.stops.map(_stopToJson).toList(),
    };
  }

  static Map<String, dynamic> _stopToJson(OrderStop s) => {
        'transportation': s.vehicle.code,
        'delivery_speed': s.speed.code,
        if (s.preference != null) 'delivery_preference': s.preference!.code,
        'pickup_latitude': s.pickupLat,
        'pickup_longitude': s.pickupLng,
        'dropoff_latitude': s.dropoffLat,
        'dropoff_longitude': s.dropoffLng,
        'pickup_address': s.pickupAddress,
        if (s.pickupBuildingName != null)
          'pickup_building_name': s.pickupBuildingName,
        if (s.pickupApartmentNumber != null)
          'pickup_apartment_number': s.pickupApartmentNumber,
        'dropoff_address': s.dropoffAddress,
        if (s.dropoffBuildingName != null)
          'dropoff_building_name': s.dropoffBuildingName,
        if (s.dropoffApartmentNumber != null)
          'dropoff_apartment_number': s.dropoffApartmentNumber,
        if (s.pickupPlaceType != null) 'pickup_place_type': s.pickupPlaceType,
        if (s.dropoffPlaceType != null)
          'dropoff_place_type': s.dropoffPlaceType,
        if (s.packageSize != null) 'package_size': s.packageSize,
        if (s.pickupNotes != null) 'pickup_notes': s.pickupNotes,
        if (s.dropoffNotes != null) 'dropoff_notes': s.dropoffNotes,
        if (s.storeName != null) 'store_name': s.storeName,
        if (s.shoppingRequest != null) 'shopping_request': s.shoppingRequest,
        'is_already_paid': s.isAlreadyPaid,
        if (s.expectedOrderValue != null)
          'expected_order_value': s.expectedOrderValue,
        'sender_name': s.senderName,
        'sender_phone': s.senderPhone,
        'receiver_name': s.receiverName,
        'receiver_phone': s.receiverPhone,
        if (s.insideThePackage != null)
          'inside_the_package': s.insideThePackage,
        'collect_payment': s.collectPayment,
        if (s.collectAmount != null) 'collect_amount': s.collectAmount,
      };
}
