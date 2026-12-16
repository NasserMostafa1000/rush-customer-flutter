import 'package:equatable/equatable.dart';

/// The four Rush services (backend `services.id` 1–4).
enum ServiceKind {
  sendPackage(1),
  receivePackage(2),
  personalShopping(3),
  requestDelivery(4);

  const ServiceKind(this.id);

  final int id;

  static ServiceKind fromId(int id) => ServiceKind.values.firstWhere(
        (k) => k.id == id,
        orElse: () => ServiceKind.sendPackage,
      );
}

enum DeliverySpeed {
  standard('standard'),
  rush('rush');

  const DeliverySpeed(this.code);
  final String code;
}

enum VehicleType {
  motorcycle('motorcycle'),
  car('car');

  const VehicleType(this.code);
  final String code;

  static VehicleType? tryParse(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final v in VehicleType.values) {
      if (v.code == code) return v;
    }
    return null;
  }
}

/// Backend `delivery_preferences.code` values.
enum DeliveryPreference {
  callOnArrival('call_on_arrival'),
  dontKnock('dont_knock_on_the_door'),
  leaveAtReception('leave_at_reception'),
  ringBell('ring_the_bell');

  const DeliveryPreference(this.code);
  final String code;
}

/// A deliverable service with **per-km** rates from the admin (`GET /services`).
class DeliveryService extends Equatable {
  const DeliveryService({
    required this.id,
    required this.name,
    required this.standardPrice,
    required this.carPricePerKm,
    this.currency = 'AED',
    this.minOrderFee = 0,
    this.appCommission = 5,
    this.rushFee = 0,
  });

  final int id;
  final String name;

  /// Admin `standard_price` — AED per kilometre.
  final double standardPrice;

  /// Admin `car_price_per_km` — AED per kilometre when a car is chosen.
  final double carPricePerKm;
  final String currency;

  /// Dashboard fixed fee added to every order on top of the km price.
  final double minOrderFee;

  /// Dashboard platform fee per order.
  final double appCommission;

  /// Dashboard flat Rush In Minutes fee (kept by the app).
  final double rushFee;

  ServiceKind get kind => ServiceKind.fromId(id);

  /// Per-kilometre rate for the chosen vehicle (motorcycle = standard).
  /// Rush is a flat [rushFee] on top, not a different km rate.
  double perKmFor(VehicleType? vehicle) =>
      vehicle == VehicleType.car ? carPricePerKm : standardPrice;

  @override
  List<Object?> get props => [
        id,
        name,
        standardPrice,
        carPricePerKm,
        currency,
        minOrderFee,
        appCommission,
        rushFee,
      ];
}

/// Vehicle option from `GET /transportations` (car / motorcycle).
class TransportationOption extends Equatable {
  const TransportationOption({
    required this.id,
    required this.code,
    required this.label,
    required this.surchargePrice,
    this.currency = 'AED',
  });

  final int id;
  final String code;
  final String label;
  final double surchargePrice;
  final String currency;

  VehicleType? get vehicleType => VehicleType.tryParse(code);

  @override
  List<Object?> get props => [id, code, label, surchargePrice, currency];
}

/// Public loyalty settings from `GET /loyalty`.
class LoyaltySettings extends Equatable {
  const LoyaltySettings({
    required this.aedPerPoint,
    this.inviteRewardPoints = 0,
    this.minCompletedOrdersForInvite = 0,
  });

  final double aedPerPoint;
  final int inviteRewardPoints;
  final int minCompletedOrdersForInvite;

  static const LoyaltySettings fallback = LoyaltySettings(aedPerPoint: 0.1);

  @override
  List<Object?> get props =>
      [aedPerPoint, inviteRewardPoints, minCompletedOrdersForInvite];
}
