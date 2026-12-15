import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../checkout/data/card_payment.dart';
import '../../data/repositories/payments_repository_impl.dart';
import '../../domain/entities/payment_card.dart';
import '../../domain/repositories/payments_repository.dart';

final paymentsRepositoryProvider = Provider<PaymentsRepository>(
  (ref) => PaymentsRepositoryImpl(ref.watch(dioProvider)),
);

/// Raised when the customer closes Stripe's card form.
class CardSetupCancelled implements Exception {
  const CardSetupCancelled();
}

class CardsNotifier extends AsyncNotifier<List<PaymentCard>> {
  PaymentsRepository get _repo => ref.read(paymentsRepositoryProvider);

  @override
  Future<List<PaymentCard>> build() async => (await _repo.cards()).getOrThrow();

  /// SetupIntent → Stripe card form (3-D Secure included) → save on Rush.
  Future<PaymentCard> addWithStripe() async {
    final setup = (await _repo.startCardSetup()).getOrThrow();
    final result = await CardPayment.collectCard(
      clientSecret: setup.clientSecret,
      publishableKey: setup.publishableKey,
    );
    if (result == CardPaymentResult.cancelled) throw const CardSetupCancelled();
    if (result != CardPaymentResult.paid) {
      throw Exception(CardPayment.lastError ?? 'Card not saved');
    }
    final card =
        (await _repo.confirmCardSetup(setup.setupIntentId)).getOrThrow();
    ref.invalidateSelf();
    await future;
    return card;
  }

  Future<void> remove(String id) async {
    (await _repo.removeCard(id)).getOrThrow();
    if (ref.read(selectedSavedCardProvider) == id) {
      ref.read(selectedSavedCardProvider.notifier).state = null;
    }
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

/// Card picked at checkout. null = pay with a new card in Stripe's sheet.
final selectedSavedCardProvider = StateProvider<String?>((ref) => null);
