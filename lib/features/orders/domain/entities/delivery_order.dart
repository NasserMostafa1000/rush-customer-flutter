import 'package:equatable/equatable.dart';

import '../../../home/domain/entities/delivery_service.dart';

enum OrderStatus {
  pendingPayment('pending_payment'),
  confirmed('confirmed'),
  awaitingCash('awaiting_cash'),
  awaitingDriver('awaiting_driver'),
  driverAssigned('driver_assigned'),
  pickedUp('picked_up'),
  delivered('delivered'),
  cancelled('cancelled');

  const OrderStatus(this.code);
  final String code;

  static OrderStatus fromCode(String? code) {
    final normalized = code?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) {
      return OrderStatus.awaitingDriver;
    }
    return OrderStatus.values.firstWhere(
      (s) => s.code == normalized,
      orElse: () => OrderStatus.awaitingDriver,
    );
  }

  /// Canonical backend `status_id` (see Rush-Backend `OrderStatus`).
  static OrderStatus fromStatusId(int? id) => switch (id) {
        1 => OrderStatus.pendingPayment,
        2 => OrderStatus.confirmed,
        3 => OrderStatus.driverAssigned,
        4 => OrderStatus.pickedUp,
        5 => OrderStatus.delivered,
        6 => OrderStatus.cancelled,
        7 => OrderStatus.awaitingCash,
        8 => OrderStatus.awaitingDriver,
        _ => OrderStatus.awaitingDriver,
      };

  bool get isActive =>
      this != OrderStatus.delivered && this != OrderStatus.cancelled;

  bool get isCancellable =>
      this == OrderStatus.pendingPayment ||
      this == OrderStatus.confirmed ||
      this == OrderStatus.awaitingCash ||
      this == OrderStatus.awaitingDriver;

  /// Position on the 4-step customer timeline (0 = placed … 3 = delivered).
  int get timelineStep => switch (this) {
        OrderStatus.pendingPayment ||
        OrderStatus.confirmed ||
        OrderStatus.awaitingCash ||
        OrderStatus.awaitingDriver =>
          0,
        OrderStatus.driverAssigned => 1,
        OrderStatus.pickedUp => 2,
        OrderStatus.delivered => 3,
        OrderStatus.cancelled => -1,
      };
}

enum PaymentMethod { card, cash }

enum Payer { sender, receiver }

/// One leg of an order (backend `order_details`). Multi-store orders have
/// several stops sharing one dropoff-per-leg structure.
class OrderStop extends Equatable {
  const OrderStop({
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.senderName,
    required this.senderPhone,
    required this.receiverName,
    required this.receiverPhone,
    this.storeName,
    this.shoppingRequest,
    this.isAlreadyPaid = false,
    this.expectedOrderValue,
    this.packageSize,
    this.insideThePackage,
    this.pickupNotes,
    this.dropoffNotes,
    this.pickupBuildingName,
    this.pickupApartmentNumber,
    this.dropoffBuildingName,
    this.dropoffApartmentNumber,
    this.vehicle = VehicleType.motorcycle,
    this.speed = DeliverySpeed.standard,
    this.preference,
  });

  final String pickupAddress;
  final String dropoffAddress;
  final double pickupLat;
  final double pickupLng;
  final double dropoffLat;
  final double dropoffLng;
  final String senderName;
  final String senderPhone;
  final String receiverName;
  final String receiverPhone;
  final String? storeName;
  final String? shoppingRequest;
  final bool isAlreadyPaid;
  final double? expectedOrderValue;
  final String? packageSize;
  final String? insideThePackage;
  final String? pickupNotes;
  final String? dropoffNotes;
  final String? pickupBuildingName;
  final String? pickupApartmentNumber;
  final String? dropoffBuildingName;
  final String? dropoffApartmentNumber;
  final VehicleType vehicle;
  final DeliverySpeed speed;
  final DeliveryPreference? preference;

  @override
  List<Object?> get props => [
        pickupAddress,
        dropoffAddress,
        pickupLat,
        pickupLng,
        dropoffLat,
        dropoffLng,
        senderName,
        senderPhone,
        receiverName,
        receiverPhone,
        storeName,
        shoppingRequest,
        isAlreadyPaid,
        expectedOrderValue,
        packageSize,
        insideThePackage,
        pickupNotes,
        dropoffNotes,
        pickupBuildingName,
        pickupApartmentNumber,
        dropoffBuildingName,
        dropoffApartmentNumber,
        vehicle,
        speed,
        preference,
      ];
}

/// Public rider card (`order.driver`).
class DriverInfo extends Equatable {
  const DriverInfo({
    required this.id,
    required this.name,
    required this.phone,
    this.photoUrl,
    this.vehicle = VehicleType.motorcycle,
    this.vehicleModel,
    this.vehicleColor,
    this.plateNumber,
    this.rating = 4.9,
  });

  final String id;
  final String name;
  final String phone;
  final String? photoUrl;
  final VehicleType vehicle;
  final String? vehicleModel;
  final String? vehicleColor;
  final String? plateNumber;
  final double rating;

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        photoUrl,
        vehicle,
        vehicleModel,
        vehicleColor,
        plateNumber,
        rating,
      ];
}

class TimelineEvent extends Equatable {
  const TimelineEvent({
    required this.status,
    required this.occurredAt,
    this.note,
  });

  final OrderStatus status;
  final DateTime occurredAt;
  final String? note;

  @override
  List<Object?> get props => [status, occurredAt, note];
}

class DeliveryOrder extends Equatable {
  const DeliveryOrder({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.status,
    required this.paymentMethod,
    required this.payer,
    required this.subtotal,
    required this.discount,
    required this.tip,
    required this.total,
    required this.stops,
    required this.createdAt,
    this.distanceKm,
    this.estimatedPickupMinutes,
    this.estimatedDeliveryMinutes,
    this.scheduledAt,
    this.deliveredAt,
    this.rating,
    this.ratingComment,
    this.cancellationReason,
    this.driver,
    this.timeline = const [],
    this.promoCode,
    this.transactionId,
    this.paidAt,
  });

  final String id;
  final int serviceId;
  final String serviceName;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final Payer payer;
  final double subtotal;
  final double discount;
  final double tip;
  final double total;
  final List<OrderStop> stops;
  final DateTime createdAt;
  final double? distanceKm;
  final int? estimatedPickupMinutes;
  final int? estimatedDeliveryMinutes;
  final DateTime? scheduledAt;
  final DateTime? deliveredAt;
  final int? rating;
  final String? ratingComment;
  final String? cancellationReason;
  final DriverInfo? driver;
  final List<TimelineEvent> timeline;
  final String? promoCode;
  final String? transactionId;
  final DateTime? paidAt;

  ServiceKind get kind => ServiceKind.fromId(serviceId);
  bool get canCancel => status.isCancellable;
  bool get canRate => status == OrderStatus.delivered && rating == null;
  bool get isMultiStop => stops.length > 1;

  OrderStop get firstStop => stops.first;
  OrderStop get lastStop => stops.last;

  DeliveryOrder copyWith({
    OrderStatus? status,
    DriverInfo? driver,
    List<TimelineEvent>? timeline,
    int? rating,
    String? ratingComment,
    String? cancellationReason,
    DateTime? deliveredAt,
    String? transactionId,
    DateTime? paidAt,
  }) {
    return DeliveryOrder(
      id: id,
      serviceId: serviceId,
      serviceName: serviceName,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      payer: payer,
      subtotal: subtotal,
      discount: discount,
      tip: tip,
      total: total,
      stops: stops,
      createdAt: createdAt,
      distanceKm: distanceKm,
      estimatedPickupMinutes: estimatedPickupMinutes,
      estimatedDeliveryMinutes: estimatedDeliveryMinutes,
      scheduledAt: scheduledAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      rating: rating ?? this.rating,
      ratingComment: ratingComment ?? this.ratingComment,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      driver: driver ?? this.driver,
      timeline: timeline ?? this.timeline,
      promoCode: promoCode,
      transactionId: transactionId ?? this.transactionId,
      paidAt: paidAt ?? this.paidAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        serviceId,
        status,
        paymentMethod,
        payer,
        subtotal,
        discount,
        tip,
        total,
        stops,
        createdAt,
        distanceKm,
        estimatedPickupMinutes,
        estimatedDeliveryMinutes,
        scheduledAt,
        deliveredAt,
        rating,
        ratingComment,
        cancellationReason,
        driver,
        timeline,
        promoCode,
        transactionId,
        paidAt,
      ];
}

/// Poll-friendly live tracking snapshot (`GET /orders/{id}/tracking`).
class TrackingInfo extends Equatable {
  const TrackingInfo({
    required this.orderId,
    required this.status,
    this.driver,
    this.riderLat,
    this.riderLng,
    this.etaMinutes,
    this.progress = 0,
  });

  final String orderId;
  final OrderStatus status;
  final DriverInfo? driver;
  final double? riderLat;
  final double? riderLng;
  final int? etaMinutes;

  /// 0..1 progress of the delivery leg (mock / derived).
  final double progress;

  @override
  List<Object?> get props =>
      [orderId, status, driver, riderLat, riderLng, etaMinutes, progress];
}

/// Payload for `POST /orders`.
class CreateOrderRequest extends Equatable {
  const CreateOrderRequest({
    required this.serviceId,
    required this.serviceName,
    required this.stops,
    required this.paymentMethod,
    required this.payer,
    required this.subtotal,
    required this.discount,
    required this.tip,
    required this.total,
    this.distanceKm,
    this.promoCode,
    this.loyaltyPointsToRedeem = 0,
    this.scheduledAt,
    this.estimatedPickupMinutes,
    this.estimatedDeliveryMinutes,
  });

  final int serviceId;
  final String serviceName;
  final List<OrderStop> stops;
  final PaymentMethod paymentMethod;
  final Payer payer;
  final double subtotal;
  final double discount;
  final double tip;
  final double total;
  final double? distanceKm;
  final String? promoCode;
  final int loyaltyPointsToRedeem;
  final DateTime? scheduledAt;
  final int? estimatedPickupMinutes;
  final int? estimatedDeliveryMinutes;

  @override
  List<Object?> get props => [
        serviceId,
        stops,
        paymentMethod,
        payer,
        subtotal,
        discount,
        tip,
        total,
        distanceKm,
        promoCode,
        loyaltyPointsToRedeem,
        scheduledAt,
      ];
}

enum OrderScope { active, history }
