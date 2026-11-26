import 'package:dartz/dartz.dart';

import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/payment_card.dart';
import '../../domain/repositories/payments_repository.dart';

/// In-memory cards (resets on app restart).
class MockPaymentsRepository implements PaymentsRepository {
  final List<PaymentCard> _cards = [
    const PaymentCard(
      id: 'card_1',
      brand: 'Visa',
      last4: '4242',
      holder: 'Rush Customer',
      expiry: '12/28',
      isDefault: true,
    ),
  ];

  @override
  ResultFuture<List<PaymentCard>> cards() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return Right(List.unmodifiable(_cards));
  }

  @override
  ResultFuture<PaymentCard> addCard(PaymentCard card) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final saved = PaymentCard(
      id: 'card_${DateTime.now().microsecondsSinceEpoch}',
      brand: card.brand,
      last4: card.last4,
      holder: card.holder,
      expiry: card.expiry,
      isDefault: _cards.isEmpty,
    );
    _cards.add(saved);
    return Right(saved);
  }

  @override
  ResultVoid removeCard(String id) async {
    final removed = _cards.where((c) => c.id == id).toList();
    _cards.removeWhere((c) => c.id == id);
    if (removed.any((c) => c.isDefault) && _cards.isNotEmpty) {
      _cards[0] = _cards[0].copyWith(isDefault: true);
    }
    return const Right(null);
  }

  @override
  ResultVoid setDefault(String id) async {
    for (var i = 0; i < _cards.length; i++) {
      _cards[i] = _cards[i].copyWith(isDefault: _cards[i].id == id);
    }
    return const Right(null);
  }
}
