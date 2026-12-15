import 'package:equatable/equatable.dart';

/// A card saved on Stripe. Rush only ever sees brand, last 4 and expiry.
class PaymentCard extends Equatable {
  const PaymentCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiry,
    this.isDefault = false,
    this.expired = false,
  });

  factory PaymentCard.fromJson(Map<String, dynamic> j) => PaymentCard(
        id: '${j['id']}',
        brand: '${j['brand'] ?? 'card'}',
        last4: '${j['last4'] ?? ''}',
        expiry: '${j['expiry'] ?? ''}',
        isDefault: j['is_default'] == true,
        expired: j['expired'] == true,
      );

  final String id;

  /// Stripe brand code: visa, mastercard, amex…
  final String brand;
  final String last4;

  /// `MM/YY`.
  final String expiry;
  final bool isDefault;
  final bool expired;

  String get brandLabel => switch (brand.toLowerCase()) {
        'visa' => 'Visa',
        'mastercard' => 'Mastercard',
        'amex' => 'American Express',
        'discover' => 'Discover',
        'unionpay' => 'UnionPay',
        'jcb' => 'JCB',
        'diners' => 'Diners Club',
        _ => 'Card',
      };

  String get label => '$brandLabel •••• $last4';

  @override
  List<Object?> get props => [id, brand, last4, expiry, isDefault, expired];
}
