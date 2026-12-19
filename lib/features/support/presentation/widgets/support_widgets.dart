import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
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

  /// Figma support icons (box / card / user / help).
  String get asset => switch (this) {
        IssueType.delay || IssueType.damaged => 'assets/figma/sup_box.svg',
        IssueType.payment => 'assets/figma/sup_card.svg',
        IssueType.account => 'assets/figma/sup_user.svg',
        IssueType.other => 'assets/figma/sup_help.svg',
      };

  IconData get icon => switch (this) {
        IssueType.delay => Icons.schedule_rounded,
        IssueType.damaged => Icons.broken_image_outlined,
        IssueType.payment => Icons.payments_outlined,
        IssueType.account => Icons.person_outline_rounded,
        IssueType.other => Icons.help_outline_rounded,
      };
}

/// Figma 373:4118 — white row, icon tile, status pill, chevron.
class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.ticket, required this.onTap});

  final SupportTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (bg, fg, icon) = switch (ticket.status) {
      TicketStatus.open ||
      TicketStatus.inProgress =>
        (const Color(0xFFE5F3FF), const Color(0xFF0074E9), 'sup_clock'),
      TicketStatus.resolved =>
        (const Color(0xFFEDF7E9), const Color(0xFF267413), 'sup_check'),
      TicketStatus.closed =>
        (const Color(0xFFF0F0F3), const Color(0xFF666B80), 'sup_info_status'),
    };
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 57,
        padding: const EdgeInsetsDirectional.fromSTEB(11, 0, 12, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE4EBE6), width: 0.7),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F8E9),
                borderRadius: BorderRadius.circular(11),
              ),
              child: SvgPicture.asset(
                ticket.issueType.asset,
                width: 23,
                height: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF101A15),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${ticket.id} · ${Formatters.dateTime(ticket.createdAt, context.languageCode)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.4,
                      height: 1.35,
                      color: Color(0xFF60677D),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 25,
              padding: const EdgeInsetsDirectional.fromSTEB(8, 0, 10, 0),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/figma/$icon.svg',
                    width: 12,
                    height: 12,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    ticket.status.label(l10n),
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 11),
            Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: SvgPicture.asset(
                'assets/figma/sup_chev.svg',
                width: 14,
                height: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma small title bar: 35 white back circle, 15 w500 title, actions.
class SupportTitleBar extends StatelessWidget {
  const SupportTitleBar({super.key, required this.title, required this.onBack, this.actions});

  final String title;
  final VoidCallback onBack;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 35,
            height: 35,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Transform.flip(
              flipX: Directionality.of(context) == TextDirection.rtl,
              child: SvgPicture.asset(
                'assets/figma/t_back.svg',
                width: 20,
                height: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: Color(0xFF101A15),
            ),
          ),
        ),
        if (actions != null) actions!,
      ],
    );
  }
}
