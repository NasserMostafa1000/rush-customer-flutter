import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/addresses_repository_impl.dart';
import '../../domain/entities/saved_address.dart';
import '../../domain/repositories/addresses_repository.dart';

final addressesRepositoryProvider = Provider<AddressesRepository>((ref) {
  if (EnvConfig.useMock) return MockAddressesRepository();
  return AddressesRepositoryImpl(ref.watch(dioProvider));
});

/// Saved addresses with add / update / delete actions.
class AddressesNotifier extends AsyncNotifier<List<SavedAddress>> {
  AddressesRepository get _repo => ref.read(addressesRepositoryProvider);

  @override
  Future<List<SavedAddress>> build() async {
    if (!ref.watch(authControllerProvider).isAuthenticated) return [];
    return (await _repo.list()).getOrThrow();
  }

  Future<void> save(SavedAddress address, {required bool isNew}) async {
    final saved = isNew
        ? (await _repo.add(address)).getOrThrow()
        : (await _repo.update(address)).getOrThrow();
    final current = state.valueOrNull ?? [];
    state = AsyncData(
      isNew
          ? [...current, saved]
          : [for (final a in current) a.id == saved.id ? saved : a],
    );
  }

  Future<void> remove(int id) async {
    (await _repo.delete(id)).getOrThrow();
    state = AsyncData([
      for (final a in state.valueOrNull ?? <SavedAddress>[])
        if (a.id != id) a,
    ]);
  }
}

final addressesProvider =
    AsyncNotifierProvider<AddressesNotifier, List<SavedAddress>>(
  AddressesNotifier.new,
);
