import 'package:flutter/foundation.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

/// Result of asking the customer to pay a card order.
enum CardPaymentResult { paid, cancelled, failed, notNeeded }

/// Stripe on the device. The backend creates every intent (no secret key in
/// the app) and confirms the order by webhook only.
abstract final class CardPayment {
  /// `payment` object returned by `POST /orders` (client secret + key).
  static Map<String, dynamic>? lastCreated;

  /// Why the last attempt failed (Stripe's own text), shown to the customer.
  static String? lastError;

  static String? _appliedKey;

  static String? get _returnUrl => defaultTargetPlatform == TargetPlatform.iOS
      ? 'rush://stripe-redirect'
      : null;

  /// Applies the publishable key once (reading it before it is set throws).
  static Future<void> ensureStripe(String key) async {
    if (_appliedKey == key) return;
    Stripe.publishableKey = key;
    // Bank pages (3-D Secure / OTP) opened outside the app return through
    // rush:// (registered in Info.plist); Stripe consumes the URL itself.
    Stripe.urlScheme = 'rush';
    await Stripe.instance.applySettings();
    _appliedKey = key;
  }

  static Future<CardPaymentResult> payLastCreated() async {
    final p = lastCreated;
    lastCreated = null;
    lastError = null;
    final secret = p?['client_secret'] as String?;
    final key = p?['publishable_key'] as String?;
    if (p == null ||
        p['method'] != 'card' ||
        p['status'] == 'paid' ||
        secret == null ||
        secret.contains('_fake') ||
        key == null ||
        key.isEmpty) {
      return CardPaymentResult.notNeeded;
    }
    try {
      await ensureStripe(key);
      if (p['saved_card_id'] != null) {
        final result = await _finishSavedCard(p, secret);
        if (result != null) return result;
        // Declined: let the customer pay this same intent with another card.
      }
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: secret,
          merchantDisplayName: 'Rush',
          returnURL: _returnUrl,
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return CardPaymentResult.paid;
    } on StripeException catch (e) {
      debugPrint('Stripe: ${e.error.code} ${e.error.message}');
      lastError = e.error.localizedMessage ?? e.error.message;
      return e.error.code == FailureCode.Canceled
          ? CardPaymentResult.cancelled
          : CardPaymentResult.failed;
    } on Object catch (e) {
      debugPrint('Stripe error: $e');
      lastError = e.toString();
      return CardPaymentResult.failed;
    }
  }

  /// Saved card charged by the server: nothing to do, or 3-D Secure.
  /// Returns null when the bank declined and another card is needed.
  static Future<CardPaymentResult?> _finishSavedCard(
    Map<String, dynamic> p,
    String secret,
  ) async {
    switch (p['stripe_status']) {
      case 'succeeded' || 'processing':
        return CardPaymentResult.paid;
      case 'requires_action':
        // 3-D Secure / OTP inside Stripe's own screen.
        final intent = await Stripe.instance
            .handleNextAction(secret, returnURL: _returnUrl);
        return intent.status == PaymentIntentsStatus.Succeeded ||
                intent.status == PaymentIntentsStatus.Processing
            ? CardPaymentResult.paid
            : CardPaymentResult.failed;
      default:
        lastError = p['error'] as String?;
        return null;
    }
  }

  /// Shows Stripe's card form for a SetupIntent (saving a card).
  static Future<CardPaymentResult> collectCard({
    required String clientSecret,
    required String publishableKey,
  }) async {
    lastError = null;
    try {
      await ensureStripe(publishableKey);
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          setupIntentClientSecret: clientSecret,
          merchantDisplayName: 'Rush',
          returnURL: _returnUrl,
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return CardPaymentResult.paid;
    } on StripeException catch (e) {
      lastError = e.error.localizedMessage ?? e.error.message;
      return e.error.code == FailureCode.Canceled
          ? CardPaymentResult.cancelled
          : CardPaymentResult.failed;
    }
  }
}
