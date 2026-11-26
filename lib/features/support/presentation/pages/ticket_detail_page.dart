import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../domain/entities/support_ticket.dart';
import '../providers/support_providers.dart';
import '../widgets/support_widgets.dart';

class TicketDetailPage extends ConsumerWidget {
  const TicketDetailPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ticket = ref.watch(ticketProvider(ticketId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketNumber(ticketId))),
      body: AsyncValueView<SupportTicket>(
        value: ticket,
        onRetry: () => ref.invalidate(ticketProvider(ticketId)),
        data: (t) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(t.subject, style: context.textTheme.titleLarge),
                ),
                StatusChip(label: t.status.label(l10n), color: t.status.color),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.submittedOn(Formatters.dateTime(t.createdAt, context.languageCode)),
              style: context.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            RushCard(
              child: Column(
                children: [
                  SummaryRow(label: l10n.issueType, value: t.issueType.label(l10n)),
                  if (t.orderId != null)
                    SummaryRow(label: l10n.orderNumberLabel, value: t.orderId!),
                  if (t.attachmentUrl != null)
                    SummaryRow(label: l10n.attachments, value: l10n.fileAttached),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RushCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.issueDescription, style: context.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Text(t.description, style: context.textTheme.bodyMedium),
                ],
              ),
            ),
            if (t.adminNote != null) ...[
              const SizedBox(height: 16),
              RushCard(
                color: AppColors.primarySoft,
                borderColor: AppColors.primaryTint,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.support_agent_rounded, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(t.adminNote!, style: context.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
