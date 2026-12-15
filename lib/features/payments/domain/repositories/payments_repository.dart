import '../../../../core/utils/typedefs.dart';
import '../entities/payment_card.dart';

/// Step 1 of saving a card: a Stripe SetupIntent for the card sheet.
class CardSetup {
  const CardSetup({
    required this.setupIntentId,
    required this.clientSecret,
    required this.publishableKey,
  });

  final String setupIntentId;
  final String clientSecret;
  final String publishableKey;
}

/// Saved cards (Stripe PaymentMethods attached to the user's Customer).
abstract interface class PaymentsRepository {
  ResultFuture<List<PaymentCard>> cards();

  /// The customer agreed to save the card for future payments.
  ResultFuture<CardSetup> startCardSetup();

  /// Stores the card once Stripe's sheet confirmed the SetupIntent.
  ResultFuture<PaymentCard> confirmCardSetup(String setupIntentId);

  ResultVoid removeCard(String id);

  ResultVoid setDefault(String id);
}
