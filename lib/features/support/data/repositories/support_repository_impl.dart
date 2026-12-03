import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/repositories/support_repository.dart';

SupportTicket _ticketFromJson(Map<String, dynamic> j) => SupportTicket(
      id: (j['id'] ?? '').toString(),
      orderId: Json.toStringOrNull(j['order_id']),
      issueType: IssueType.fromCode(Json.toStringOrNull(j['issue_type'])),
      subject: (j['subject'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      status: TicketStatus.fromCode(Json.toStringOrNull(j['status'])),
      attachmentUrl: Json.toStringOrNull(j['attachment_url']),
      adminNote: Json.toStringOrNull(j['admin_note']),
      createdAt: Json.toDate(j['created_at']) ?? DateTime.now(),
    );

/// Backend-backed tickets (`/support/tickets`).
class SupportRepositoryImpl implements SupportRepository {
  const SupportRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  ResultFuture<List<SupportTicket>> tickets({TicketStatus? status}) {
    return ResultMapper.guard(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiConstants.supportTickets,
        queryParameters: {if (status != null) 'status': status.code},
      );
      return Json.asMapList(res.data?['tickets']).map(_ticketFromJson).toList();
    });
  }

  @override
  ResultFuture<SupportTicket> ticket(String id) {
    return ResultMapper.guard(() async {
      final res =
          await _dio.get<Map<String, dynamic>>(ApiConstants.supportTicket(id));
      return _ticketFromJson(Json.asMap(res.data?['ticket']));
    });
  }

  @override
  ResultFuture<SupportTicket> create(CreateTicketRequest request) {
    return ResultMapper.guard(() async {
      final path = request.attachmentPath;
      final res = await _dio.post<Map<String, dynamic>>(
        ApiConstants.supportTickets,
        data: FormData.fromMap({
          'issue_type': request.issueType.code,
          'subject': request.subject,
          'description': request.description,
          if (request.orderId != null && request.orderId!.isNotEmpty)
            'order_id': request.orderId,
          if (path != null) 'attachment': await MultipartFile.fromFile(path),
        }),
        options: Options(contentType: Headers.multipartFormDataContentType),
      );
      return _ticketFromJson(Json.asMap(res.data?['ticket']));
    });
  }
}

/// In-memory tickets for `USE_MOCK=true`.
class MockSupportRepository implements SupportRepository {
  MockSupportRepository() {
    final now = DateTime.now();
    _items.addAll([
      SupportTicket(
        id: 'TKT-4821',
        issueType: IssueType.delay,
        subject: 'Courier is late',
        description: 'My package was supposed to arrive an hour ago.',
        status: TicketStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 1)),
        orderId: 'RSH-100245',
        adminNote: 'We are checking with the rider.',
      ),
      SupportTicket(
        id: 'TKT-3310',
        issueType: IssueType.payment,
        subject: 'Charged twice',
        description: 'I was charged twice for the same order.',
        status: TicketStatus.resolved,
        createdAt: now.subtract(const Duration(days: 6)),
        adminNote: 'Refund issued. Please allow 3–5 business days.',
      ),
    ]);
  }

  final List<SupportTicket> _items = [];

  @override
  ResultFuture<List<SupportTicket>> tickets({TicketStatus? status}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return Right([
      for (final t in _items)
        if (status == null || t.status == status) t,
    ]);
  }

  @override
  ResultFuture<SupportTicket> ticket(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    for (final t in _items) {
      if (t.id == id) return Right(t);
    }
    return const Left(ServerFailure(message: 'Ticket not found.'));
  }

  @override
  ResultFuture<SupportTicket> create(CreateTicketRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final ticket = SupportTicket(
      id: 'TKT-${1000 + Random().nextInt(8999)}',
      issueType: request.issueType,
      subject: request.subject,
      description: request.description,
      status: TicketStatus.open,
      createdAt: DateTime.now(),
      orderId: request.orderId,
      attachmentUrl: request.attachmentPath,
    );
    _items.insert(0, ticket);
    return Right(ticket);
  }
}
