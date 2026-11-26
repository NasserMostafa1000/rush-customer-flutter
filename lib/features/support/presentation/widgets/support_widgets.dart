import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../domain/entities/support_ticket.dart';

extension TicketStatusUi on TicketStatus {
  String label(AppLocalizations l10n) => switch (this) {
        TicketStatus.open => l10n.ticketOpen,
        TicketStatus.inProgress => l10n.ticketInProgress,
        TicketStatus.resolved => l10n.ticketResolved,
        TicketStatus.closed => l10n.ticketClosed,
      };

  Color get color => switch (this) {
        TicketStatus.open => AppColors.info,
        TicketStatus.inProgress => AppColors.secondaryDark,
        TicketStatus.resolved => AppColors.success,
        TicketStatus.closed => AppColors.grey500,
      };
}

extension IssueTypeUi on IssueType {
  String label(AppLocalizations l10n) => switch (this) {
        IssueType.delay => l10n.issueDelay,
        IssueType.damaged => l10n.issueDamaged,
        IssueType.payment => l10n.issuePayment,
        IssueType.account => l10n.issueAccount,
        IssueType.other => l10n.issueOther,
      };

  IconData get icon => switch (this) {
        IssueType.delay => Icons.schedule_rounded,
        IssueType.damaged => Icons.broken_image_outlined,
        IssueType.payment => Icons.payments_outlined,
        IssueType.account => Icons.person_outline_rounded,
        IssueType.other => Icons.help_outline_rounded,
      };
}

class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.ticket, required this.onTap});

  final SupportTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RushCard(
      onTap: onTap,
      radius: 16,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ticket.issueType.icon, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.subject,
                  style: context.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '#${ticket.id} · ${Formatters.date(ticket.createdAt, context.languageCode)}',
                  style: context.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          StatusChip(label: ticket.status.label(l10n), color: ticket.status.color),
        ],
      ),
    );
  }
}
