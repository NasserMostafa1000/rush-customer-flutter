import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/helpers/result_mapper.dart';
import '../../data/repositories/mock_payments_repository.dart';
import '../../domain/entities/payment_card.dart';
import '../../domain/repositories/payments_repository.dart';

final paymentsRepositoryProvider =
    Provider<PaymentsRepository>((ref) => MockPaymentsRepository());

class CardsNotifier extends AsyncNotifier<List<PaymentCard>> {
  PaymentsRepository get _repo => ref.read(paymentsRepositoryProvider);

  @override
  Future<List<PaymentCard>> build() async => (await _repo.cards()).getOrThrow();

  Future<void> add(PaymentCard card) async {
    (await _repo.addCard(card)).getOrThrow();
    ref.invalidateSelf();
    await future;
  }

  Future<void> remove(String id) async {
    (await _repo.removeCard(id)).getOrThrow();
    ref.invalidateSelf();
    await future;
  }

  Future<void> makeDefault(String id) async {
    (await _repo.setDefault(id)).getOrThrow();
    ref.invalidateSelf();
    await future;
  }
}

final cardsProvider = AsyncNotifierProvider<CardsNotifier, List<PaymentCard>>(
  CardsNotifier.new,
);
