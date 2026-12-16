part of 'delivery_order.dart';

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
    this.canChangeDropoff = false,
    this.serverCanCancel,
    this.pricingBreakdown,
    this.locationChangeFee,
    this.locationChangeKm,
    this.dropoffWaitStartedAt,
    this.nextStop,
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
  final bool canChangeDropoff;

  /// Server `can_cancel` (also true while waiting in a driver queue).
  final bool? serverCanCancel;
  final LocationChangePricing? pricingBreakdown;
  final double? locationChangeFee;
  final double? locationChangeKm;
  final DateTime? dropoffWaitStartedAt;

  /// Where the driver is heading now (pickup N of M, or the drop-off).
  final TripStop? nextStop;

  ServiceKind get kind => ServiceKind.fromId(serviceId);
  bool get canCancel => serverCanCancel ?? status.isCancellable;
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
    List<OrderStop>? stops,
    double? subtotal,
    double? total,
    bool? canChangeDropoff,
    bool? serverCanCancel,
    LocationChangePricing? pricingBreakdown,
    double? locationChangeFee,
    double? locationChangeKm,
    DateTime? dropoffWaitStartedAt,
  }) {
    return DeliveryOrder(
      id: id,
      serviceId: serviceId,
      serviceName: serviceName,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      payer: payer,
      subtotal: subtotal ?? this.subtotal,
      discount: discount,
      tip: tip,
      total: total ?? this.total,
      stops: stops ?? this.stops,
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
      canChangeDropoff: canChangeDropoff ?? this.canChangeDropoff,
      serverCanCancel: serverCanCancel ?? this.serverCanCancel,
      pricingBreakdown: pricingBreakdown ?? this.pricingBreakdown,
      locationChangeFee: locationChangeFee ?? this.locationChangeFee,
      locationChangeKm: locationChangeKm ?? this.locationChangeKm,
      dropoffWaitStartedAt: dropoffWaitStartedAt ?? this.dropoffWaitStartedAt,
      nextStop: nextStop,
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
        canChangeDropoff,
        serverCanCancel,
        pricingBreakdown,
        locationChangeFee,
        locationChangeKm,
        dropoffWaitStartedAt,
        nextStop,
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
    this.stops = const [],
    this.nextStop,
    this.queue,
  });

  final String orderId;
  final OrderStatus status;
  final DriverInfo? driver;
  final double? riderLat;
  final double? riderLng;
  final int? etaMinutes;

  /// 0..1 progress of the delivery leg (mock / derived).
  final double progress;

  /// Every pickup, then every drop-off.
  final List<TripStop> stops;

  /// Where the driver is heading now; null before accept and after delivery.
  final TripStop? nextStop;

  /// Set while the order waits behind others in the driver's queue:
  /// no live tracking until its turn.
  final QueueInfo? queue;

  @override
  List<Object?> get props => [
        queue,
        orderId,
        status,
        driver,
        riderLat,
        riderLng,
        etaMinutes,
        stops,
        nextStop,
      ];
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
    this.savedCardId,
    this.promoCode,
    this.invoicePhotoPath,
    this.baseFee = 0,
    this.rushFee = 0,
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

  /// Saved Stripe card to charge (card orders); null opens the card sheet.
  final String? savedCardId;
  final String? promoCode;

  /// Minimum order fee already inside [subtotal] (server adds it otherwise).
  final double baseFee;

  /// Flat Rush In Minutes fee already inside [subtotal].
  final double rushFee;

  /// Local path of the store invoice photo (personal shopping).
  final String? invoicePhotoPath;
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
        savedCardId,
        promoCode,
        invoicePhotoPath,
        loyaltyPointsToRedeem,
        scheduledAt,
      ];
}

enum OrderScope { active, history }

/// Place of an accepted Standard order in its driver's queue.
class QueueInfo extends Equatable {
  const QueueInfo({
    required this.position,
    required this.ahead,
    required this.startsInMinutes,
  });

  /// 1-based place among the driver's orders (2 = next after the current).
  final int position;

  /// Orders the driver finishes before heading to this pickup.
  final int ahead;

  /// Estimated minutes until the driver starts toward the pickup.
  final int startsInMinutes;

  @override
  List<Object?> get props => [position, ahead, startsInMinutes];
}
