import '../../../../core/utils/typedefs.dart';
import '../entities/support_ticket.dart';

abstract interface class SupportRepository {
  /// `GET /support/tickets?status=`
  ResultFuture<List<SupportTicket>> tickets({TicketStatus? status});

  /// `GET /support/tickets/{id}`
  ResultFuture<SupportTicket> ticket(String id);

  /// `POST /support/tickets`
  ResultFuture<SupportTicket> create(CreateTicketRequest request);
}
