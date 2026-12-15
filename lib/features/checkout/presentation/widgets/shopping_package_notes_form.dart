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

  String _prefAsset(DeliveryPreference p) => switch (p) {
        DeliveryPreference.callOnArrival => AssetPaths.iconPrefCallArrival,
        DeliveryPreference.dontKnock => AssetPaths.iconPrefDontKnock,
        DeliveryPreference.leaveAtReception => AssetPaths.iconPrefReception,
        DeliveryPreference.ringBell => AssetPaths.iconPrefRingBell,
      };

  IconData _prefIcon(DeliveryPreference p) => switch (p) {
        DeliveryPreference.callOnArrival => Icons.phone_in_talk_outlined,
        DeliveryPreference.dontKnock => Icons.notifications_off_outlined,
        DeliveryPreference.leaveAtReception => Icons.notifications_outlined,
        DeliveryPreference.ringBell => Icons.notifications_active_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final top = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.primarySoft,
          padding: EdgeInsets.fromLTRB(16, top + 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _RoundBack(onTap: widget.onBack),
                  const Spacer(),
                  const AiAssistantButton(),
                  const SizedBox(width: 8),
                  _RoundIconBtn(
                    icon: Icons.headset_mic_outlined,
                    onTap: () => context.push(RoutePaths.support),
                  ),
                  const SizedBox(width: 8),
                  _RoundIconBtn(
                    icon: Icons.notifications_none_rounded,
                    badge: true,
                    onTap: () => context.push(RoutePaths.notifications),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                widget.formKey != null
                    ? '4 of 7 · ${l10n.stepPackage}'
                    : '4 of 7 · ${l10n.stepDetails}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.packageStepTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  color: AppColors.grey900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.packageStepSubtitle,
                style: const TextStyle(
                  color: AppColors.grey600,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Form(
            key: widget.formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              children: [
                if (widget.formKey != null) ...[
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.grey300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.whatsInsideRequired,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    hint: l10n.whatsInside,
                    required: true,
                    initialValue: draft.stops.first.details,
                    onChanged: (v) => notifier.setStop(
                      0,
                      draft.stops.first.copyWith(details: v),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Text(
                  l10n.deliveryPreferenceOptional,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 112,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DeliveryPreference.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final p = DeliveryPreference.values[i];
                      final selected = draft.preference == p;
                      return SizedBox(
                        width: 100,
                        child: Material(
                          color: selected ? AppColors.primary : AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => notifier
                                .update((d) => d.copyWith(preference: p)),
                            child: Ink(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: selected ? 0 : 1.2,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                                child: Column(
                                  children: [
                                    ColorFiltered(
                                      colorFilter: ColorFilter.mode(
                                        selected
                                            ? AppColors.white
                                            : AppColors.primary,
                                        BlendMode.srcIn,
                                      ),
                                      child: Image.asset(
                                        _prefAsset(p),
                                        width: 28,
                                        height: 28,
                                        errorBuilder: (_, __, ___) => Icon(
                                          _prefIcon(p),
                                          size: 26,
                                          color: selected
                                              ? AppColors.white
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Expanded(
                                      child: Text(
                                        _prefLabel(p),
                                        textAlign: TextAlign.center,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.textTheme.labelSmall
                                            ?.copyWith(
                                          color: selected
                                              ? AppColors.white
                                              : AppColors.grey800,
                                          fontWeight: FontWeight.w600,
                                          height: 1.15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.deliveryNotes,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                    Text(
                      '${_notes.text.characters.length} / 200',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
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
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 16),
                Material(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                  child: CheckboxListTile(
                    value: draft.termsAccepted,
                    onChanged: (v) => notifier
                        .update((d) => d.copyWith(termsAccepted: v ?? false)),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.primary,
                    contentPadding: const EdgeInsetsDirectional.only(end: 12),
                    title: Text(
                      l10n.agreePackageTerms,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey800,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
