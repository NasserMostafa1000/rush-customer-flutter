part of 'create_ticket_page.dart';

/// Form state and submission for the create-ticket page.
abstract class _CreateTicketLogic extends ConsumerState<CreateTicketPage> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _orderId = TextEditingController();
  IssueType _type = IssueType.account;
  bool _relatedToOrder = false;
  String? _attachmentPath;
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
          attachmentPath: _attachmentPath,
        ),
      );
      if (!mounted) return;
      context.showSnackBar(
        '${l10n.ticketCreated} · ${l10n.ticketNumber(ticket.id)}',
      );
      context.pushReplacement(RoutePaths.ticketDetailPath(ticket.id));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      context.showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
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
}
