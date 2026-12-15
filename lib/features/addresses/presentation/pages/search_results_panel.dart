part of 'location_picker_page.dart';

class _SearchResultsPanel extends ConsumerWidget {
  const _SearchResultsPanel({
    required this.query,
    required this.remote,
    required this.remoteLoading,
    required this.onSuggestion,
    required this.onCurrentLocation,
    required this.onPlace,
    required this.onUseTypedAddress,
  });

  final String query;
  final List<PlaceSuggestion>? remote;
  final bool remoteLoading;
  final ValueChanged<PlaceSuggestion> onSuggestion;
  final VoidCallback onCurrentLocation;
  final ValueChanged<Place> onPlace;
  final VoidCallback onUseTypedAddress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saved =
        ref.watch(addressesProvider).asData?.value ?? const <SavedAddress>[];
    // Google results when the live search answered; local catalog otherwise.
    final useRemote = query.isNotEmpty && remote != null;
    final results = useRemote ? const <Place>[] : PlacesCatalog.search(query);

    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(16),
      color: AppColors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 280),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            ListTile(
              leading: const Icon(
                Icons.my_location_rounded,
                color: AppColors.primary,
              ),
              title: Text(l10n.useCurrentLocation),
              onTap: onCurrentLocation,
            ),
            if (query.isNotEmpty)
              ListTile(
                leading: const Icon(
                  Icons.edit_location_alt_outlined,
                  color: AppColors.primary,
                ),
                title: Text(l10n.useTypedAddress),
                subtitle:
                    Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: onUseTypedAddress,
              ),
            if (query.isEmpty && saved.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child:
                    Text(l10n.savedPlaces, style: context.textTheme.labelLarge),
              ),
              for (final a in saved)
                ListTile(
                  leading: Icon(
                    switch (a.label) {
                      AddressLabel.home => Icons.home_rounded,
                      AddressLabel.work => Icons.work_rounded,
                      AddressLabel.other => Icons.place_rounded,
                    },
                    color: AppColors.primary,
                  ),
                  title: Text(
                    switch (a.label) {
                      AddressLabel.home => l10n.labelHome,
                      AddressLabel.work => l10n.labelWork,
                      AddressLabel.other => l10n.labelOther,
                    },
                  ),
                  subtitle: Text(
                    a.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onPlace(a.toPlace()),
                ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                query.isEmpty ? l10n.nearbyPlaces : l10n.searchPlaces,
                style: context.textTheme.labelLarge,
              ),
            ),
            if (remoteLoading && query.isNotEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (useRemote)
              if (remote!.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(l10n.noResults, textAlign: TextAlign.center),
                )
              else
                for (final s in remote!)
                  ListTile(
                    leading: const Icon(
                      Icons.place_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(s.title),
                    subtitle: s.subtitle.isEmpty
                        ? null
                        : Text(
                            s.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    onTap: () => onSuggestion(s),
                  )
            else if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(l10n.noResults, textAlign: TextAlign.center),
              )
            else
              for (final p in results)
                ListTile(
                  leading: const Icon(
                    Icons.place_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(p.name),
                  subtitle: Text(
                    p.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onPlace(p),
                ),
          ],
        ),
      ),
    );
  }
}

extension _LocationPickerFields on _LocationPickerPageState {
  List<Widget> _addressFields(VoidCallback onAddressChanged) {
    final l10n = context.l10n;
    return [
      Text(
        widget.args.title,
        style: context.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        l10n.locationPickerHint,
        style: context.textTheme.bodySmall?.copyWith(
          color: AppColors.grey500,
        ),
      ),
      const SizedBox(height: 14),
      Text(
        l10n.addressLine,
        style: context.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.black,
        ),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _address,
        maxLines: 3,
        minLines: 2,
        textInputAction: TextInputAction.next,
        cursorColor: AppColors.primary,
        style: AppTextStyles.input,
        decoration: InputDecoration(
          hintText: l10n.enterAddressManually,
          filled: true,
          fillColor: const Color(0xFFF7F8F4),
          prefixIcon: const Icon(
            Icons.edit_location_alt_outlined,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.grey300,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.grey300,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
            ),
          ),
        ),
        onChanged: (_) => onAddressChanged(),
      ),
      const SizedBox(height: 12),
      if (widget.args.askPlaceType) ...[
        // Home: apartment + building. Work: office + building.
        Row(
          children: [
            for (final (type, icon, label) in [
              ('home', Icons.home_outlined, l10n.labelHome),
              ('work', Icons.work_outline_rounded, l10n.labelWork),
            ]) ...[
              if (type == 'work') const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  showCheckmark: false,
                  avatar: Icon(icon, size: 18, color: AppColors.primary),
                  label: SizedBox(
                    width: double.infinity,
                    child: Text(label, textAlign: TextAlign.center),
                  ),
                  selected: _placeType == type,
                  selectedColor: AppColors.primarySoft,
                  backgroundColor: AppColors.white,
                  side: BorderSide(
                    color: _placeType == type
                        ? AppColors.primary
                        : AppColors.grey300,
                  ),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                  onSelected: (_) {
                    _placeType = type;
                    onAddressChanged();
                  },
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
      ],
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _building,
              textInputAction: TextInputAction.next,
              cursorColor: AppColors.primary,
              style: AppTextStyles.input,
              decoration: InputDecoration(
                labelText: l10n.buildingName,
                filled: true,
                fillColor: const Color(0xFFF7F8F4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _apartment,
              textInputAction: TextInputAction.done,
              cursorColor: AppColors.primary,
              style: AppTextStyles.input,
              decoration: InputDecoration(
                labelText: widget.args.askPlaceType && _placeType == 'work'
                    ? l10n.officeNumber
                    : l10n.apartmentNumber,
                filled: true,
                fillColor: const Color(0xFFF7F8F4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    ];
  }
}
