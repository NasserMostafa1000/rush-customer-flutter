import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/network/access_token_provider.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/models/app_user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (EnvConfig.useMock) return const MockAuthRepository();
  return AuthRepositoryImpl(AuthRemoteDataSource(ref.watch(dioProvider)));
});

enum AuthStatus { unauthenticated, authenticated }

class AuthState {
  const AuthState({required this.status, this.user});

  final AuthStatus status;
  final AppUser? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isGuest => false;
  bool get hasAccess => isAuthenticated;
}

/// Owns the current session (authenticated user + token only).
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    // Drop any legacy guest bypass from earlier builds.
    prefs.remove(StorageKeys.guestMode);

    final token = ref.read(accessTokenProvider);
    final rawUser = prefs.getString(StorageKeys.userJson);

    if (token != null && rawUser != null) {
      try {
        final user = AppUserModel.fromJson(
          jsonDecode(rawUser) as Map<String, dynamic>,
        );
        return AuthState(status: AuthStatus.authenticated, user: user);
      } catch (_) {
        // Corrupt cache — fall through to unauthenticated.
      }
    }
    return const AuthState(status: AuthStatus.unauthenticated);
  }

  void signIn(AuthSession session) {
    final prefs = ref.read(sharedPreferencesProvider);
    ref.read(accessTokenProvider.notifier).set(session.token);
    prefs
      ..setString(
        StorageKeys.userJson,
        jsonEncode(AppUserModel.toJson(session.user)),
      )
      ..remove(StorageKeys.pendingInviteCode)
      ..remove(StorageKeys.guestMode);
    state = AuthState(status: AuthStatus.authenticated, user: session.user);

    // Apply the account's preferred language to the UI (local only).
    final lang = session.user.language;
    if (AppConstants.supportedLocales.contains(lang)) {
      ref.read(localeProvider.notifier).setLanguageCode(lang);
    }
  }

  void updateUser(AppUser user) {
    ref
        .read(sharedPreferencesProvider)
        .setString(StorageKeys.userJson, jsonEncode(AppUserModel.toJson(user)));
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  bool _signingOut = false;

  Future<void> signOut() async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      if (state.isAuthenticated) {
        await ref.read(pushNotificationServiceProvider).unregisterCurrentToken();
        // Best effort — never block logout on network failures.
        await ref.read(authRepositoryProvider).logout();
      }
      ref.read(accessTokenProvider.notifier).set(null);
      ref.read(sharedPreferencesProvider).remove(StorageKeys.userJson);
      ref.read(sharedPreferencesProvider).remove(StorageKeys.guestMode);
      state = const AuthState(status: AuthStatus.unauthenticated);
    } finally {
      _signingOut = false;
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Current user or null (guest / signed out).
final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authControllerProvider).user,
);
