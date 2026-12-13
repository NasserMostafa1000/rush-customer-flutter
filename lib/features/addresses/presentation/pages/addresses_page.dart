import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../domain/entities/saved_address.dart';
import '../providers/addresses_providers.dart';

extension AddressLabelUi on AddressLabel {
  IconData get icon => switch (this) {
        AddressLabel.home => Icons.home_rounded,
        AddressLabel.work => Icons.work_rounded,
        AddressLabel.other => Icons.place_rounded,
      };
}

/// Saved addresses list with delete confirmation.
class AddressesPage extends ConsumerWidget {
  const AddressesPage({super.key});

  String _label(BuildContext context, AddressLabel label) => switch (label) {
        AddressLabel.home => context.l10n.labelHome,
        AddressLabel.work => context.l10n.labelWork,
        AddressLabel.other => context.l10n.labelOther,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final addresses = ref.watch(addressesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedAddresses)),
      body: AsyncValueView<List<SavedAddress>>(
        value: addresses,
        onRetry: () => ref.invalidate(addressesProvider),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.location_off_outlined,
              title: l10n.noAddresses,
              body: l10n.noAddressesBody,
              action: PrimaryButton(
                label: l10n.addAddress,
                onPressed: () => context.push(RoutePaths.addressEdit),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final a = list[i];
              return RushCard(
                onTap: () => context.push(RoutePaths.addressEdit, extra: a),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(a.label.icon, color: AppColors.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _label(context, a.label),
                            style: context.textTheme.titleSmall,
                          ),
                          Text(
                            a.address,
                            style: context.textTheme.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                      ),
                      onPressed: () async {
                        final ok = await confirmDialog(
                          context,
                          title: l10n.deleteAddressTitle,
                          confirmLabel: l10n.delete,
                          cancelLabel: l10n.cancel,
                          destructive: true,
                        );
                        if (!ok) return;
                        await ref.read(addressesProvider.notifier).remove(a.id);
                        if (context.mounted) {
                          context.showSnackBar(l10n.addressDeleted);
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: addresses.valueOrNull?.isEmpty ?? true
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(RoutePaths.addressEdit),
              icon: const Icon(Icons.add_location_alt_rounded),
              label: Text(l10n.addAddress),
            ),
    );
  }
}
