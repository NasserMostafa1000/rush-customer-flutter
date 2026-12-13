import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (EnvConfig.useMock) return const MockProfileRepository();
  return ProfileRepositoryImpl(ref.watch(dioProvider));
});

/// Updates the signed-in user and keeps [authControllerProvider] in sync.
class ProfileActions {
  const ProfileActions(this._ref);

  final Ref _ref;

  Future<void> update({
    String? name,
    String? email,
    bool? pushEnabled,
    String? language,
    File? photo,
  }) async {
    final current = _ref.read(currentUserProvider);
    if (current == null) return;
    final user = (await _ref.read(profileRepositoryProvider).update(
              current: current,
              name: name,
              email: email,
              pushEnabled: pushEnabled,
              language: language,
              photo: photo,
            ))
        .getOrThrow();
    _ref.read(authControllerProvider.notifier).updateUser(user);
  }

  Future<void> updatePassword({
    required String password,
    required String passwordConfirmation,
    String? currentPassword,
  }) async {
    final current = _ref.read(currentUserProvider);
    if (current == null) return;
    final user = (await _ref.read(profileRepositoryProvider).updatePassword(
              current: current,
              password: password,
              passwordConfirmation: passwordConfirmation,
              currentPassword: currentPassword,
            ))
        .getOrThrow();
    _ref.read(authControllerProvider.notifier).updateUser(user);
  }

  Future<void> updateLanguage(String language) async {
    final current = _ref.read(currentUserProvider);
    if (current == null) return;
    final user = (await _ref.read(profileRepositoryProvider).updateLanguage(
              current: current,
              language: language,
            ))
        .getOrThrow();
    _ref.read(authControllerProvider.notifier).updateUser(user);
  }
}

final profileActionsProvider = Provider<ProfileActions>(ProfileActions.new);
