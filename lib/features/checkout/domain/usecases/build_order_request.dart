import '../../../../core/helpers/formatters.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../entities/order_draft.dart';
import 'calculate_price.dart';

/// Maps the wizard [OrderDraft] + [PriceBreakdown] to the API payload.
class BuildOrderRequest {
  const BuildOrderRequest();

  CreateOrderRequest call({
    required DeliveryService service,
    required OrderDraft draft,
    required PriceBreakdown price,
    String? savedCardId,
  }) {
    final isPackage = draft.kind == ServiceKind.sendPackage ||
        draft.kind == ServiceKind.receivePackage;
    final sharedNotes = draft.notes.trim().isEmpty ? null : draft.notes.trim();

    final stops = [
      for (final (i, s) in draft.stops.indexed)
        OrderStop(
          collectPayment: draft.payer == Payer.receiver &&
              i == draft.collectStopIndex.clamp(0, draft.stops.length - 1),
          collectAmount: draft.isMultiStop
              ? ((s.collectAmount ?? 0) > 0 ? s.collectAmount : null)
              : draft.collectGoods &&
                      i ==
                          draft.goodsStopIndex
                              .clamp(0, draft.stops.length - 1) &&
                      (draft.collectAmount ?? 0) > 0
                  ? draft.collectAmount
                  : null,
          pickupAddress: s.pickup!.fullAddress,
          dropoffAddress: s.dropoff!.fullAddress,
          pickupLat: s.pickup!.latitude,
          pickupLng: s.pickup!.longitude,
          dropoffLat: s.dropoff!.latitude,
          dropoffLng: s.dropoff!.longitude,
          pickupBuildingName: s.pickup!.buildingName.trim().isEmpty
              ? null
              : s.pickup!.buildingName.trim(),
          pickupApartmentNumber: s.pickup!.apartmentNumber.trim().isEmpty
              ? null
              : s.pickup!.apartmentNumber.trim(),
          dropoffBuildingName: s.dropoff!.buildingName.trim().isEmpty
              ? null
              : s.dropoff!.buildingName.trim(),
          dropoffApartmentNumber: s.dropoff!.apartmentNumber.trim().isEmpty
              ? null
              : s.dropoff!.apartmentNumber.trim(),
          pickupPlaceType:
              s.pickup!.placeType.isEmpty ? null : s.pickup!.placeType,
          dropoffPlaceType:
              s.dropoff!.placeType.isEmpty ? null : s.dropoff!.placeType,
          senderName: isPackage ? draft.senderName : _storeOr(s, 'Store'),
          senderPhone: Formatters.uaePhone(
            isPackage ? draft.senderPhone : draft.receiverPhone,
          ),
          receiverName: s.legReceiverName.trim().isNotEmpty
              ? s.legReceiverName.trim()
              : draft.receiverName,
          receiverPhone: Formatters.uaePhone(
            s.legReceiverPhone.trim().isNotEmpty
                ? s.legReceiverPhone.trim()
                : draft.receiverPhone,
          ),
          storeName: isPackage ? null : s.storeName.trim(),
          shoppingRequest: isPackage ? null : s.details.trim(),
          isAlreadyPaid: draft.isShopping && draft.alreadyPaid,
          expectedOrderValue: draft.isShopping ? draft.expectedValue : null,
          packageSize: null,
          insideThePackage: isPackage ? s.details.trim() : null,
          pickupNotes: s.pickupNotes.trim().isNotEmpty
              ? s.pickupNotes.trim()
              : sharedNotes,
          dropoffNotes: s.dropoffNotes.trim().isNotEmpty
              ? s.dropoffNotes.trim()
              : sharedNotes,
          vehicle: draft.vehicle,
          speed: draft.speed,
          preference: draft.preference,
        ),
    ];

    return CreateOrderRequest(
      serviceId: service.id,
      serviceName: service.name,
      stops: stops,
      paymentMethod: draft.paymentMethod,
      savedCardId:
          draft.paymentMethod == PaymentMethod.card ? savedCardId : null,
      payer: draft.payer,
      subtotal: price.subtotal,
      baseFee: price.minOrderFee,
      rushFee: price.rushFee,
      discount: price.discount,
      tip: price.tip,
      total: price.total,
      distanceKm: price.distanceKm,
      promoCode: draft.promoCode,
      invoicePhotoPath: draft.isShopping ? draft.invoicePhotoPath : null,
      loyaltyPointsToRedeem: price.loyaltyPointsUsed,
      scheduledAt: draft.scheduledAt,
      estimatedPickupMinutes: price.estimatedPickupMinutes,
      estimatedDeliveryMinutes: price.estimatedDeliveryMinutes,
    );
  }

  String _storeOr(StopDraft s, String fallback) =>
      s.storeName.trim().isEmpty ? fallback : s.storeName.trim();
}
