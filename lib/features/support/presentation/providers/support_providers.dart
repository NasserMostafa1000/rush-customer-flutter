import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/support_repository_impl.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/repositories/support_repository.dart';

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  if (EnvConfig.useMock) return MockSupportRepository();
  return SupportRepositoryImpl(ref.watch(dioProvider));
});

/// Tickets filtered by status (`null` = all).
final ticketsProvider = FutureProvider.autoDispose
    .family<List<SupportTicket>, TicketStatus?>((ref, status) async {
  if (!ref.watch(authControllerProvider).isAuthenticated) return [];
  final result =
      await ref.watch(supportRepositoryProvider).tickets(status: status);
  return result.getOrThrow();
});

final ticketProvider = FutureProvider.autoDispose
    .family<SupportTicket, String>((ref, id) async {
  final result = await ref.watch(supportRepositoryProvider).ticket(id);
  return result.getOrThrow();
});

Future<SupportTicket> createTicket(WidgetRef ref, CreateTicketRequest request) async {
  final ticket =
      (await ref.read(supportRepositoryProvider).create(request)).getOrThrow();
  ref.invalidate(ticketsProvider);
  return ticket;
}
