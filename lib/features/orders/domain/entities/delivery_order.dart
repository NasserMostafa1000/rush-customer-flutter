import 'package:equatable/equatable.dart';

import '../../../home/domain/entities/delivery_service.dart';
import 'location_change.dart';
import 'trip_stop.dart';

part 'delivery_order_request.dart';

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
    this.id,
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
    this.collectPayment = false,
    this.collectAmount,
    this.pickupNotes,
    this.dropoffNotes,
    this.pickupBuildingName,
    this.pickupApartmentNumber,
    this.dropoffBuildingName,
    this.dropoffApartmentNumber,
    this.pickupPlaceType,
    this.dropoffPlaceType,
    this.pickupArrivedAt,
    this.dropoffArrivedAt,
    this.vehicle = VehicleType.motorcycle,
    this.speed = DeliverySpeed.standard,
    this.preference,
  });

  /// Backend `order_details.id` (string for safe JSON ints).
  final String? id;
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

  /// This receiver pays the driver in cash (payer = receiver).
  final bool collectPayment;

  /// Goods value to collect from this receiver for the sender.
  final double? collectAmount;
  final String? pickupNotes;
  final String? dropoffNotes;
  final String? pickupBuildingName;
  final String? pickupApartmentNumber;
  final String? dropoffBuildingName;
  final String? dropoffApartmentNumber;

  /// `home` or `work`: the unit number is an apartment or an office.
  final String? pickupPlaceType;
  final String? dropoffPlaceType;
  final DateTime? pickupArrivedAt;
  final DateTime? dropoffArrivedAt;
  final VehicleType vehicle;
  final DeliverySpeed speed;
  final DeliveryPreference? preference;

  @override
  List<Object?> get props => [
        id,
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
        pickupPlaceType,
        dropoffPlaceType,
        pickupArrivedAt,
        dropoffArrivedAt,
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
    this.rating,
    this.ratingsCount = 0,
  });

  final String id;
  final String name;
  final String phone;
  final String? photoUrl;
  final VehicleType vehicle;
  final String? vehicleModel;
  final String? vehicleColor;
  final String? plateNumber;

  /// Average stars from customers; null until the first rating.
  final double? rating;
  final int ratingsCount;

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
