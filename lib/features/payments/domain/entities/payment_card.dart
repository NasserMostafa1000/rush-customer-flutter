import 'package:equatable/equatable.dart';

/// A saved payment card (only the last four digits are ever kept).
class PaymentCard extends Equatable {
  const PaymentCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.holder,
    required this.expiry,
    this.isDefault = false,
  });

  final String id;
  final String brand;
  final String last4;
  final String holder;

  /// `MM/YY`.
  final String expiry;
  final bool isDefault;

  PaymentCard copyWith({bool? isDefault}) => PaymentCard(
        id: id,
        brand: brand,
        last4: last4,
        holder: holder,
        expiry: expiry,
        isDefault: isDefault ?? this.isDefault,
      );

  @override
  List<Object?> get props => [id, brand, last4, holder, expiry, isDefault];
}
