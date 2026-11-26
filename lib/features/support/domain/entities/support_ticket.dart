import 'package:equatable/equatable.dart';

enum TicketStatus {
  open('open'),
  inProgress('in_progress'),
  resolved('resolved'),
  closed('closed');

  const TicketStatus(this.code);
  final String code;

  static TicketStatus fromCode(String? code) => TicketStatus.values.firstWhere(
        (s) => s.code == code,
        orElse: () => TicketStatus.open,
      );
}

/// Backend `issue_type` values the app can submit.
enum IssueType {
  delay('delay'),
  damaged('damaged'),
  payment('payment'),
  account('account'),
  other('other');

  const IssueType(this.code);
  final String code;

  static IssueType fromCode(String? code) => IssueType.values.firstWhere(
        (s) => s.code == code,
        orElse: () => IssueType.other,
      );
}

class SupportTicket extends Equatable {
  const SupportTicket({
    required this.id,
    required this.issueType,
    required this.subject,
    required this.description,
    required this.status,
    required this.createdAt,
    this.orderId,
    this.attachmentUrl,
    this.adminNote,
  });

  final String id;
  final IssueType issueType;
  final String subject;
  final String description;
  final TicketStatus status;
  final DateTime createdAt;
  final String? orderId;
  final String? attachmentUrl;
  final String? adminNote;

  @override
  List<Object?> get props => [
        id,
        issueType,
        subject,
        description,
        status,
        createdAt,
        orderId,
        attachmentUrl,
        adminNote,
      ];
}

/// Payload for `POST /support/tickets`.
class CreateTicketRequest extends Equatable {
  const CreateTicketRequest({
    required this.issueType,
    required this.subject,
    required this.description,
    this.orderId,
    this.hasAttachment = false,
  });

  final IssueType issueType;
  final String subject;
  final String description;
  final String? orderId;

  /// File picking is not wired yet; the flag only marks the demo attachment.
  final bool hasAttachment;

  @override
  List<Object?> get props =>
      [issueType, subject, description, orderId, hasAttachment];
}
