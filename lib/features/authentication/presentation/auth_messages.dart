import '../../../core/errors/failures.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../domain/entities/app_user.dart';

/// User-facing auth errors for the customer login and register screens.
String authFailureText(AppLocalizations l10n, Failure failure) {
  final code = (failure.code ?? '').toLowerCase();
  final message = failure.message.toLowerCase();

  if (code == 'account_not_found' ||
      message.contains('no account found') ||
      message.contains('register first')) {
    return l10n.accountNotFound;
  }
  if (code == 'driver_account' ||
      message.contains('driver app') ||
      message.contains('driver account')) {
    return l10n.driverAccountUseDriverApp;
  }
  if (code == 'phone_required' ||
      message.contains('continue with google') ||
      message.contains('كمّل بجوجل') ||
      message.contains('تابع باستخدام جوجل')) {
    return l10n.accountNotFoundGoogle;
  }
  if (failure.message.trim().isEmpty ||
      failure.rawMessage == 'Unauthorized' ||
      failure.rawMessage == 'Authentication failed') {
    return l10n.loginFailed;
  }
  return failure.message;
}

bool sessionIsDriver(AuthSession session) => session.user.isDriver;
