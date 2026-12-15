import 'package:equatable/equatable.dart';

import '../../../../shared/models/place.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../../orders/domain/entities/delivery_order.dart';

enum PackageSize { small, medium, large }

/// Single package vs store multi-order (see [OrderFlowPolicy]).
enum OrderFulfillmentMode { single, multiple }

/// One store / leg of a request. Single-leg services use exactly one stop.
class StopDraft extends Equatable {
  const StopDraft({
    this.pickup,
    this.dropoff,
    this.storeName = '',
    this.details = '',
    this.pickupNotes = '',
    this.dropoffNotes = '',
    this.legReceiverName = '',
    this.legReceiverPhone = '',
    this.collectAmount,
  });

  final Place? pickup;
  final Place? dropoff;

  /// Store name (shopping / multi-store legs).
  final String storeName;

  /// Items to buy or package contents for this leg.
  final String details;

  /// Per-stop notes sent as `pickup_notes` / `dropoff_notes`.
  final String pickupNotes;
  final String dropoffNotes;

  /// Per-order receiver (store Multiple Orders). Falls back to draft-level
  /// [OrderDraft.receiverName] when empty.
  final String legReceiverName;
  final String legReceiverPhone;

  /// Multi orders: goods value the driver collects from this customer.
  final double? collectAmount;

  StopDraft copyWith({
    Place? pickup,
    Place? dropoff,
    String? storeName,
    String? details,
    String? pickupNotes,
    String? dropoffNotes,
    String? legReceiverName,
    String? legReceiverPhone,
    double? collectAmount,
    bool clearCollectAmount = false,
  }) {
    return StopDraft(
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      storeName: storeName ?? this.storeName,
      details: details ?? this.details,
      pickupNotes: pickupNotes ?? this.pickupNotes,
      dropoffNotes: dropoffNotes ?? this.dropoffNotes,
      legReceiverName: legReceiverName ?? this.legReceiverName,
      legReceiverPhone: legReceiverPhone ?? this.legReceiverPhone,
      collectAmount:
          clearCollectAmount ? null : (collectAmount ?? this.collectAmount),
    );
  }

  @override
  List<Object?> get props => [
        pickup,
        dropoff,
        storeName,
        details,
        pickupNotes,
        dropoffNotes,
        legReceiverName,
        legReceiverPhone,
        collectAmount,
      ];
}

/// Everything the user chooses while creating an order.
class OrderDraft extends Equatable {
  const OrderDraft({
    required this.serviceId,
    this.fulfillmentMode = OrderFulfillmentMode.single,
    this.speed = DeliverySpeed.standard,
    this.vehicle = VehicleType.motorcycle,
    this.scheduledAt,
    this.stops = const [StopDraft()],
    this.senderName = '',
    this.senderPhone = '',
    this.receiverName = '',
    this.receiverPhone = '',
    this.packageSize = PackageSize.small,
    this.notes = '',
    this.termsAccepted = false,
    this.preference = DeliveryPreference.callOnArrival,
    this.alreadyPaid = false,
    this.expectedValue,
    this.invoicePhotoPath,
    this.paymentMethod = PaymentMethod.card,
    this.payer = Payer.sender,
    this.collectStopIndex = 0,
    this.collectAmount,
    this.collectGoods = false,
    this.goodsStopIndex = 0,
    this.youPay = true,
    this.promoCode,
    this.useLoyalty = false,
    this.tip = 0,
  });

  final int serviceId;
  final OrderFulfillmentMode fulfillmentMode;
  final DeliverySpeed speed;
  final VehicleType vehicle;
  final DateTime? scheduledAt;
  final List<StopDraft> stops;
  final String senderName;
  final String senderPhone;
  final String receiverName;
  final String receiverPhone;
  final PackageSize packageSize;
  final String notes;
  final bool termsAccepted;
  final DeliveryPreference preference;
  final bool alreadyPaid;
  final double? expectedValue;
  final String? invoicePhotoPath;
  final PaymentMethod paymentMethod;
  final Payer payer;

  /// Stop whose receiver pays the driver when [payer] is receiver.
  final int collectStopIndex;

  /// Goods value the driver collects for the sender, whoever pays shipping.
  final double? collectAmount;

  /// "Collect the goods value from a receiver" switch.
  final bool collectGoods;

  /// Stop whose receiver hands over the goods value.
  final int goodsStopIndex;

  /// "Will you pay?" switch: on = the customer pays online.
  final bool youPay;
  final String? promoCode;
  final bool useLoyalty;
  final double tip;

  ServiceKind get kind => ServiceKind.fromId(serviceId);
  bool get isShopping => kind == ServiceKind.personalShopping;

  /// Multi-leg: store Multiple, or legacy requestDelivery.
  bool get isMultiStop =>
      fulfillmentMode == OrderFulfillmentMode.multiple ||
      kind == ServiceKind.requestDelivery;

  Place? get firstPickup => stops.first.pickup;
  Place? get lastDropoff => stops.last.dropoff;

  bool get routeComplete =>
      stops.every((s) => s.pickup != null && s.dropoff != null);

  OrderDraft copyWith({
    OrderFulfillmentMode? fulfillmentMode,
    DeliverySpeed? speed,
    VehicleType? vehicle,
    DateTime? scheduledAt,
    bool clearSchedule = false,
    List<StopDraft>? stops,
    String? senderName,
    String? senderPhone,
    String? receiverName,
    String? receiverPhone,
    PackageSize? packageSize,
    String? notes,
    bool? termsAccepted,
    DeliveryPreference? preference,
    bool? alreadyPaid,
    double? expectedValue,
    bool clearExpectedValue = false,
    String? invoicePhotoPath,
    bool clearInvoice = false,
    PaymentMethod? paymentMethod,
    Payer? payer,
    int? collectStopIndex,
    double? collectAmount,
    bool clearCollectAmount = false,
    bool? collectGoods,
    int? goodsStopIndex,
    bool? youPay,
    String? promoCode,
    bool clearPromo = false,
    bool? useLoyalty,
    double? tip,
  }) {
    return OrderDraft(
      serviceId: serviceId,
      fulfillmentMode: fulfillmentMode ?? this.fulfillmentMode,
      speed: speed ?? this.speed,
      vehicle: vehicle ?? this.vehicle,
      scheduledAt: clearSchedule ? null : scheduledAt ?? this.scheduledAt,
      stops: stops ?? this.stops,
      senderName: senderName ?? this.senderName,
      senderPhone: senderPhone ?? this.senderPhone,
      receiverName: receiverName ?? this.receiverName,
      receiverPhone: receiverPhone ?? this.receiverPhone,
      packageSize: packageSize ?? this.packageSize,
      notes: notes ?? this.notes,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      preference: preference ?? this.preference,
      alreadyPaid: alreadyPaid ?? this.alreadyPaid,
      expectedValue:
          clearExpectedValue ? null : expectedValue ?? this.expectedValue,
      invoicePhotoPath:
          clearInvoice ? null : invoicePhotoPath ?? this.invoicePhotoPath,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      payer: payer ?? this.payer,
      collectStopIndex: collectStopIndex ?? this.collectStopIndex,
      collectAmount:
          clearCollectAmount ? null : collectAmount ?? this.collectAmount,
      collectGoods: collectGoods ?? this.collectGoods,
      goodsStopIndex: goodsStopIndex ?? this.goodsStopIndex,
      youPay: youPay ?? this.youPay,
      promoCode: clearPromo ? null : promoCode ?? this.promoCode,
      useLoyalty: useLoyalty ?? this.useLoyalty,
      tip: tip ?? this.tip,
    );
  }

  @override
  List<Object?> get props => [
        serviceId,
        fulfillmentMode,
        speed,
        vehicle,
        scheduledAt,
        stops,
        senderName,
        senderPhone,
        receiverName,
        receiverPhone,
        packageSize,
        notes,
        termsAccepted,
        preference,
        alreadyPaid,
        expectedValue,
        invoicePhotoPath,
        paymentMethod,
        payer,
        collectStopIndex,
        collectAmount,
        collectGoods,
        goodsStopIndex,
        youPay,
        promoCode,
        useLoyalty,
        tip,
      ];
}
