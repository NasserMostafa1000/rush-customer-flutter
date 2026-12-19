part of 'shopping_flow_steps.dart';

class _ShoppingPackageNotesStepState
    extends ConsumerState<ShoppingPackageNotesStep> {
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    _notes = TextEditingController(
      text: ref.read(orderDraftProvider(widget.serviceId)).notes,
    );
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  String _prefLabel(DeliveryPreference p) {
    final l10n = context.l10n;
    return switch (p) {
      DeliveryPreference.callOnArrival => l10n.prefCallArrival,
      DeliveryPreference.dontKnock => l10n.prefDontKnock,
      DeliveryPreference.leaveAtReception => l10n.prefReception,
      DeliveryPreference.ringBell => l10n.prefRingBell,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final top = MediaQuery.paddingOf(context).top;

    const ink = Color(0xFF171717);
    const muted = Color(0xFF737373);
    const sectionTitle = TextStyle(
      color: ink,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.4,
    );

    return ColoredBox(
      color: const Color(0xFFF8FBF6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FigmaRoundIcon(
                      asset: FigmaIcons.arrowLeft,
                      flipInRtl: true,
                      onTap: widget.onBack,
                    ),
                    const Spacer(),
                    const FigmaHeaderActions(),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  '4 of 7 · ${widget.formKey != null ? l10n.stepPackage : l10n.stepDetails}',
                  style: const TextStyle(
                    color: Color(0xFF245501),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.packageStepTitle,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    height: 29 / 24,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.packageStepSubtitle,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: Form(
                key: widget.formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFFA4A4A4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (widget.formKey != null) ...[
                      Text(l10n.whatsInsideRequired, style: sectionTitle),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 76,
                        child: AppTextField(
                          hint: l10n.whatsInside,
                          required: true,
                          maxLines: 2,
                          initialValue: draft.stops.first.details,
                          onChanged: (v) => notifier.setStop(
                            0,
                            draft.stops.first.copyWith(details: v),
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),
                    ],
                    Text(l10n.deliveryPreferenceOptional, style: sectionTitle),
                    const SizedBox(height: 16),
                    FigmaPreferenceRow<DeliveryPreference>(
                      values: DeliveryPreference.values,
                      selected: draft.preference,
                      label: _prefLabel,
                      icon: (p) => figmaPreferenceIcons[p.index],
                      onSelect: (p) =>
                          notifier.update((d) => d.copyWith(preference: p)),
                    ),
                    const SizedBox(height: 48),
                    Row(
                      children: [
                        Expanded(
                          child: Text(l10n.deliveryNotes, style: sectionTitle),
                        ),
                        Text(
                          '${_notes.text.characters.length} / 200',
                          style: const TextStyle(color: muted, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _notes,
                      hint: l10n.notesHint,
                      maxLines: 3,
                      maxLength: 200,
                      counterText: '',
                      onChanged: (v) {
                        setState(() {});
                        notifier.update((d) => d.copyWith(notes: v));
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.sealPackageHint,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 24),
                    _TermsBox(
                      checked: draft.termsAccepted,
                      text: l10n.agreePackageTerms,
                      onChanged: (v) => notifier
                          .update((d) => d.copyWith(termsAccepted: v)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


/// Figma terms box: #F8FBF6, radius 12, 20px checkbox, 14 w500 text with the
/// "Terms of Service" and "Disclaimer" phrases in bold green.
class _TermsBox extends StatelessWidget {
  const _TermsBox({
    required this.checked,
    required this.text,
    required this.onChanged,
  });

  final bool checked;
  final String text;
  final ValueChanged<bool> onChanged;

  static const _links = [
    'Terms of Service',
    'Disclaimer',
    'شروط الخدمة',
    'إخلاء المسؤولية',
  ];

  List<TextSpan> _spans() {
    final re = RegExp(_links.map(RegExp.escape).join('|'));
    final out = <TextSpan>[];
    var i = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > i) out.add(TextSpan(text: text.substring(i, m.start)));
      out.add(
        TextSpan(
          text: m.group(0),
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      i = m.end;
    }
    if (i < text.length) out.add(TextSpan(text: text.substring(i)));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FBF6),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(!checked),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (checked)
                SvgPicture.asset(
                  'assets/figma/checkbox_on.svg',
                  width: 20,
                  height: 20,
                )
              else
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(children: _spans()),
                  style: const TextStyle(
                    color: Color(0xFF171717),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
