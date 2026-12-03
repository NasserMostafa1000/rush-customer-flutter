part of 'details_review_steps.dart';

extension _DetailsStepSections on DetailsStep {
  List<Widget> _packageSection(
    BuildContext context,
    OrderDraft draft,
    OrderDraftNotifier notifier,
    AppLocalizations l10n,
  ) {
    return [
      Text(
        l10n.packageStepTitle,
        style:
            context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(
        l10n.packageStepSubtitle,
        style: context.textTheme.bodyMedium?.copyWith(color: AppColors.grey500),
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: l10n.whatsInsideRequired,
        required: true,
        initialValue: draft.stops.first.details,
        onChanged: (v) =>
            notifier.setStop(0, draft.stops.first.copyWith(details: v)),
      ),
      const SizedBox(height: 8),
    ];
  }

  List<Widget> _shoppingSection(
    BuildContext context,
    OrderDraft draft,
    OrderDraftNotifier notifier,
    AppLocalizations l10n,
  ) {
    final stop = draft.stops.first;
    final labelStyle = context.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w800,
      color: AppColors.grey900,
    );
    final starStyle = context.textTheme.titleSmall?.copyWith(
      color: AppColors.primary,
      fontWeight: FontWeight.w800,
    );

    return [
      Row(
        children: [
          const Icon(
            Icons.storefront_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l10n.storeName, style: labelStyle),
                  TextSpan(text: '*', style: starStyle),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      AppTextField(
        required: true,
        hint: l10n.storeNameHint,
        initialValue: stop.storeName,
        onChanged: (v) =>
            notifier.setStop(0, draft.stops.first.copyWith(storeName: v)),
      ),
      const SizedBox(height: 18),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: l10n.shoppingRequest, style: labelStyle),
            TextSpan(text: '*', style: starStyle),
          ],
        ),
      ),
      const SizedBox(height: 8),
      AppTextField(
        required: true,
        hint: l10n.shoppingHint,
        maxLines: 4,
        initialValue: stop.details,
        onChanged: (v) =>
            notifier.setStop(0, draft.stops.first.copyWith(details: v)),
      ),
      const SizedBox(height: 18),
      Text(l10n.orderAlreadyPaidQuestion, style: labelStyle),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: _PaidChoiceChip(
              label: l10n.alreadyPaid,
              selected: draft.alreadyPaid,
              onTap: () =>
                  notifier.update((d) => d.copyWith(alreadyPaid: true)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _PaidChoiceChip(
              label: l10n.notPaid,
              selected: !draft.alreadyPaid,
              onTap: () =>
                  notifier.update((d) => d.copyWith(alreadyPaid: false)),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: l10n.expectedValue, style: labelStyle),
            TextSpan(text: '*', style: starStyle),
          ],
        ),
      ),
      const SizedBox(height: 8),
      AppTextField(
        required: !draft.alreadyPaid,
        hint: l10n.expectedValueHint,
        initialValue: draft.expectedValue?.toStringAsFixed(0),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        onChanged: (v) => notifier.update(
          (d) => v.isEmpty
              ? d.copyWith(clearExpectedValue: true)
              : d.copyWith(expectedValue: double.tryParse(v)),
        ),
      ),
      const SizedBox(height: 18),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: l10n.invoicePhoto, style: labelStyle),
            TextSpan(
              text: ' ${l10n.invoiceOptional}',
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.grey500,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Material(
        color: AppColors.primarySoft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () =>
              notifier.update((d) => d.copyWith(invoiceAttached: true)),
          child: CustomPaint(
            painter: _DashedRRectPainter(
              color: AppColors.primary.withValues(alpha: 0.55),
              radius: 16,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 120,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    draft.invoiceAttached
                        ? Icons.check_circle_rounded
                        : Icons.file_upload_outlined,
                    color: AppColors.primary,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    draft.invoiceAttached
                        ? l10n.invoiceAttached
                        : l10n.uploadFile,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.uploadFileFormats,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
    ];
  }

  List<Widget> _multiSection(
    BuildContext context,
    OrderDraft draft,
    OrderDraftNotifier notifier,
    AppLocalizations l10n,
  ) {
    return [
      for (var i = 0; i < draft.stops.length; i++) ...[
        RushCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppAssetIcon(
                    AssetPaths.iconRequestDelivery,
                    size: 28,
                    fallbackIcon: Icons.alt_route_rounded,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.stopN('${i + 1}'),
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                  if (draft.stops.length > 1)
                    IconButton(
                      onPressed: () => notifier.removeStop(i),
                      tooltip: l10n.removeStop,
                      icon: const Icon(Icons.close_rounded),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: l10n.storeName,
                required: true,
                initialValue: draft.stops[i].storeName,
                onChanged: (v) =>
                    notifier.setStop(i, draft.stops[i].copyWith(storeName: v)),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: l10n.shoppingRequest,
                hint: l10n.shoppingHint,
                required: true,
                maxLines: 2,
                initialValue: draft.stops[i].details,
                onChanged: (v) =>
                    notifier.setStop(i, draft.stops[i].copyWith(details: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (draft.stops.length < 3)
        OutlinedButton.icon(
          onPressed: notifier.addStop,
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.addStop),
        ),
    ];
  }
}
