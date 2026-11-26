import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../domain/entities/support_ticket.dart';
import '../providers/support_providers.dart';
import '../widgets/support_widgets.dart';

/// Create New Support Ticket — Rush (4).
class CreateTicketPage extends ConsumerStatefulWidget {
  const CreateTicketPage({super.key});

  @override
  ConsumerState<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends ConsumerState<CreateTicketPage> {
  static const _maxDescription = 500;

  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _orderId = TextEditingController();
  IssueType _type = IssueType.account;
  bool _relatedToOrder = false;
  bool _attachment = false;
  bool _saving = false;

  @override
  void dispose() {
    _description.dispose();
    _orderId.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      final desc = _description.text.trim();
      final ticket = await createTicket(
        ref,
        CreateTicketRequest(
          issueType: _type,
          subject:
              '${_type.label(l10n)} · ${desc.length > 40 ? '${desc.substring(0, 40)}…' : desc}',
          description: desc,
          orderId: !_relatedToOrder || _orderId.text.trim().isEmpty
              ? null
              : _orderId.text.trim().toUpperCase(),
          hasAttachment: _attachment,
        ),
      );
      if (!mounted) return;
      context.showSnackBar('${l10n.ticketCreated} · ${l10n.ticketNumber(ticket.id)}');
      context.pushReplacement(RoutePaths.ticketDetailPath(ticket.id));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      context.showSnackBar(e.toString().replaceFirst('Exception: ', ''), isError: true);
    }
  }

  InputDecoration _fieldDecoration({String? hint, String? prefix}) {
    return InputDecoration(
      prefixText: prefix,
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.grey200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.grey200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
          children: [
            RushPageChrome(
              title: l10n.createNewTicket,
              subtitle: l10n.createTicketHeroBody,
              unread: unread,
            ),
            const SizedBox(height: 14),
            Text(
              l10n.createTicketHero,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.grey900,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.issueType,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppColors.grey900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.selectIssueType,
              style: const TextStyle(color: AppColors.grey500, fontSize: 12),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: IssueType.values.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final t = IssueType.values[i];
                  final selected = _type == t;
                  return ChoiceChip(
                    avatar: Icon(
                      t.icon,
                      size: 18,
                      color: selected ? AppColors.primaryDeep : AppColors.grey600,
                    ),
                    label: Text(t.label(l10n)),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: AppColors.white,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.grey200,
                    ),
                    onSelected: (_) => setState(() => _type = t),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.relatedToOptional,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppColors.grey900,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    avatar: Icon(
                      Icons.inventory_2_outlined,
                      size: 18,
                      color: _relatedToOrder ? AppColors.primaryDeep : AppColors.grey600,
                    ),
                    label: Text(l10n.relatedOrder),
                    selected: _relatedToOrder,
                    showCheckmark: false,
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: AppColors.white,
                    side: BorderSide(
                      color: _relatedToOrder ? AppColors.primary : AppColors.grey200,
                    ),
                    onSelected: (_) => setState(() => _relatedToOrder = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    avatar: Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: !_relatedToOrder ? AppColors.primaryDeep : AppColors.grey600,
                    ),
                    label: Text(l10n.relatedAccount),
                    selected: !_relatedToOrder,
                    showCheckmark: false,
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: AppColors.white,
                    side: BorderSide(
                      color: !_relatedToOrder ? AppColors.primary : AppColors.grey200,
                    ),
                    onSelected: (_) => setState(() => _relatedToOrder = false),
                  ),
                ),
              ],
            ),
            if (_relatedToOrder) ...[
              const SizedBox(height: 18),
              Text(
                l10n.orderNumberOptional,
                style: const TextStyle(color: AppColors.grey500, fontSize: 12),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _orderId,
                decoration: _fieldDecoration(
                  hint: l10n.orderNumberHintShort,
                  prefix: '# ',
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              l10n.describeTheIssue,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppColors.grey900,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _description,
              maxLines: 6,
              maxLength: _maxDescription,
              onChanged: (_) => setState(() {}),
              validator: (v) =>
                  (v == null || v.trim().length < 8) ? l10n.fieldRequired : null,
              decoration: _fieldDecoration(hint: l10n.describeIssueFigma).copyWith(
                counterText: '${_description.text.length} / $_maxDescription',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.optionalLabel,
              style: const TextStyle(color: AppColors.grey500, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _attachment = !_attachment),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _attachment ? AppColors.primary : AppColors.grey200,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _attachment
                            ? Icons.check_circle_rounded
                            : Icons.add_photo_alternate_outlined,
                        color: AppColors.primary,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _attachment ? l10n.fileAttached : l10n.uploadPhotosFiles,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.attachmentHintFigma,
                        style: const TextStyle(color: AppColors.grey500, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: _saving ? null : _submit,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  l10n.submitTicket,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
