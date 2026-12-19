import 'package:equatable/equatable.dart';

import '../../../../core/utils/geo_utils.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../entities/order_draft.dart';

/// Pricing:
/// - Admin service `standard_price` / `rushing_time_price` = **AED per km**
/// - Distance charge = per-km rate × road distance
/// - Vehicle surcharge from admin transportations
/// - Flat [appCommission] platform fee
abstract final class PricingRules {
  /// Flat application / platform fee on every order.
  static const double appCommission = 5;

  /// Bill at least this many km once pickup + dropoff are set.
  static const double minBillableKm = 1;

  /// Demo promo codes (real validation happens in the backend on create).
  static const Map<String, ({double percent, double fixed})> promoCodes = {
    'RUSH10': (percent: 0.10, fixed: 0),
    'WELCOME': (percent: 0, fixed: 10),
  };

  static bool isValidPromo(String code) =>
      promoCodes.containsKey(code.trim().toUpperCase());
}

class PriceBreakdown extends Equatable {
  const PriceBreakdown({
    required this.distanceKm,
    required this.perKmRate,
    required this.baseFee,
    this.minOrderFee = 0,
    this.rushFee = 0,
    required this.distanceFee,
    required this.vehicleFee,
    required this.appCommission,
    required this.shoppingFee,
    required this.orderValue,
    required this.promoDiscount,
    required this.loyaltyDiscount,
    required this.loyaltyPointsUsed,
    required this.tip,
    required this.estimatedPickupMinutes,
    required this.estimatedDeliveryMinutes,
  });

  final double distanceKm;

  /// Admin catalog price for the selected speed — **per kilometre**.
  final double perKmRate;

  /// Same as [distanceFee] (distance × per-km rate). Kept for older call sites.
  final double baseFee;

  /// Dashboard fixed fee added to every order once the route is known.
  final double minOrderFee;

  /// Dashboard flat Rush In Minutes fee (0 for standard).
  final double rushFee;

  /// `perKmRate × billableKm`.
  final double distanceFee;

  /// Admin `transportations.surcharge_price`.
  final double vehicleFee;

  /// Flat AED 5 application commission.
  final double appCommission;

  final double shoppingFee;
  final double orderValue;
  final double promoDiscount;
  final double loyaltyDiscount;
  final int loyaltyPointsUsed;
  final double tip;
  final int estimatedPickupMinutes;

  /// Total minutes until delivery, or "—" while the route distance is unknown
  /// (otherwise the fixed pickup time alone would show, e.g. 25 min).
  String get etaText =>
      distanceKm > 0 ? '$estimatedDeliveryMinutes' : '—';

  /// Driving minutes after pickup (excludes the pickup wait), or "—".
  String get afterPickupText => distanceKm > 0
      ? '${(estimatedDeliveryMinutes - estimatedPickupMinutes).clamp(1, 999)}'
      : '—';
  final int estimatedDeliveryMinutes;

  double get deliveryFee =>
      minOrderFee + rushFee + distanceFee + vehicleFee + appCommission;
  double get discount => promoDiscount + loyaltyDiscount;

  double get subtotal => deliveryFee + shoppingFee + orderValue;

  double get total =>
      (subtotal - discount + tip).clamp(0, double.infinity).toDouble();

  @override
  List<Object?> get props => [
        distanceKm,
        perKmRate,
        baseFee,
        minOrderFee,
        rushFee,
        distanceFee,
        vehicleFee,
        appCommission,
        shoppingFee,
        orderValue,
        promoDiscount,
        loyaltyDiscount,
        loyaltyPointsUsed,
        tip,
        estimatedPickupMinutes,
        estimatedDeliveryMinutes,
      ];
}

/// Order total: min fee + (vehicle AED/km × km) + rush fee + commission.
class CalculatePrice {
  const CalculatePrice();

  PriceBreakdown call({
    required DeliveryService service,
    required OrderDraft draft,
    required int availablePoints,
    required double aedPerPoint,
    Map<VehicleType, double> vehicleSurcharges = const {},
    double? roadDistanceKm,
  }) {
    var distance = 0.0;
    for (final s in draft.stops) {
      final a = s.pickup;
      final b = s.dropoff;
      if (a != null && b != null) {
        distance += GeoUtils.roadDistanceKm(
          a.latitude,
          a.longitude,
          b.latitude,
          b.longitude,
        );
      }
    }
    // Real street distance (Google Routes) replaces the estimate when known.
    if (roadDistanceKm != null && roadDistanceKm > 0) distance = roadDistanceKm;

    // Dashboard km price per vehicle (car and motorcycle each have one).
    final perKm = service.perKmFor(draft.vehicle);

    final hasRoute = draft.routeComplete && distance > 0;
    final billableKm = hasRoute
        ? distance.clamp(PricingRules.minBillableKm, double.infinity).toDouble()
        : 0.0;
    final distanceCharge = _round(perKm * billableKm);

    // The flat vehicle surcharge was replaced by per-vehicle km prices.
    const vehicleFee = 0.0;

    final appCommission = service.appCommission;
    // Shown from the start so the customer sees the minimum before the route.
    final minOrderFee = service.minOrderFee;
    final rushFee = draft.speed == DeliverySpeed.rush ? service.rushFee : 0.0;

    final orderValue = (draft.isShopping && !draft.alreadyPaid)
        ? (draft.expectedValue ?? 0)
        : 0.0;

    final fee =
        minOrderFee + rushFee + distanceCharge + vehicleFee + appCommission;

    var promo = 0.0;
    final code = draft.promoCode?.trim().toUpperCase();
    if (code != null && PricingRules.promoCodes.containsKey(code)) {
      final rule = PricingRules.promoCodes[code]!;
      promo = _round(fee * rule.percent + rule.fixed).clamp(0, fee).toDouble();
    }

    var loyalty = 0.0;
    var pointsUsed = 0;
    if (draft.useLoyalty && availablePoints > 0 && aedPerPoint > 0) {
      final maxDiscount = (fee - promo).clamp(0, double.infinity).toDouble();
      final wanted = availablePoints * aedPerPoint;
      loyalty = _round(wanted < maxDiscount ? wanted : maxDiscount);
      pointsUsed =
          (loyalty / aedPerPoint).ceil().clamp(0, availablePoints).toInt();
    }

    final pickupMin = draft.speed == DeliverySpeed.rush ? 8 : 25;
    final legs = draft.stops.length;
    final deliveryMin = pickupMin +
        (distance * (draft.speed == DeliverySpeed.rush ? 2.2 : 3.5)).round() +
        (legs - 1) * 10;

    return PriceBreakdown(
      distanceKm: _round(distance),
      perKmRate: _round(perKm),
      baseFee: distanceCharge,
      minOrderFee: _round(minOrderFee),
      rushFee: _round(rushFee),
      distanceFee: distanceCharge,
      vehicleFee: _round(vehicleFee),
      appCommission: appCommission,
      shoppingFee: 0,
      orderValue: orderValue,
      promoDiscount: promo,
      loyaltyDiscount: loyalty,
      loyaltyPointsUsed: pointsUsed,
      tip: draft.tip,
      estimatedPickupMinutes: pickupMin,
      estimatedDeliveryMinutes: deliveryMin,
    );
  }

  static double _round(double v) => (v * 100).round() / 100;
}
