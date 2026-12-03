import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInResult {
  const GoogleSignInResult({
    required this.idToken,
    this.email,
    this.name,
  });

  final String idToken;
  final String? email;
  final String? name;
}

/// Returns null when the user dismisses the Google sheet.
Future<GoogleSignInResult?> signInWithGoogle() async {
  final account = await GoogleSignIn(
    scopes: const ['email', 'profile'],
    serverClientId:
        '375189815692-7d43vdgu4r1d2ijhrbnahshkmaef92hk.apps.googleusercontent.com',
  ).signIn();
  if (account == null) return null;
  final auth = await account.authentication;
  final idToken = auth.idToken;
  if (idToken == null || idToken.isEmpty) {
    throw StateError('Google did not return an ID token');
  }
  return GoogleSignInResult(
    idToken: idToken,
    email: account.email,
    name: account.displayName,
  );
}
