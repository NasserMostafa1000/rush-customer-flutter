import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/ai_assistant_button.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../domain/entities/delivery_order.dart';
import '../providers/orders_providers.dart';
import '../widgets/order_widgets.dart';

part 'orders_page_cards.dart';

/// Orders tab — Figma My orders (Active / Past).
class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage>
    with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFFF7F7F5);

  late final TabController _tabs;
  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _RoundIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => context.go(RoutePaths.home),
                    ),
                    const Spacer(),
                    const AiAssistantButton(),
                    const SizedBox(width: 8),
                    _RoundIconButton(
                      icon: Icons.headset_mic_outlined,
                      onTap: () => context.push(RoutePaths.support),
                    ),
                    const SizedBox(width: 10),
                    _RoundIconButton(
                      icon: Icons.notifications_none_rounded,
                      showDot: unread > 0,
                      onTap: () => context.push(RoutePaths.notifications),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.myOrders,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.grey900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.ordersSubtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grey500,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),
                _OrdersSearchField(
                  controller: _searchCtrl,
                  hint: l10n.searchOrders,
                  onChanged: (v) => setState(() => _search = v.trim()),
                ),
                const SizedBox(height: 14),
                _OrdersSegmentTabs(
                  controller: _tabs,
                  activeLabel: l10n.activeTab,
                  pastLabel: l10n.historyTab,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          Expanded(
            child: !auth.isAuthenticated
                ? _SignedOutEmpty(
                    onSignIn: () => context.push(RoutePaths.login),
                  )
                : TabBarView(
                    controller: _tabs,
                    children: [
                      _OrdersList(
                        scope: OrderScope.active,
                        search: _search,
                        tip: l10n.ordersPastTip,
                      ),
                      _OrdersList(
                        scope: OrderScope.history,
                        search: _search,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.grey200),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.grey900),
              if (showDot)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(width: 7, height: 7),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrdersSearchField extends StatelessWidget {
  const _OrdersSearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      cursorColor: AppColors.primary,
      style: AppTextStyles.input,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.grey400, fontSize: 15),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.grey400),
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
      ),
    );
  }
}

class _OrdersSegmentTabs extends StatelessWidget {
  const _OrdersSegmentTabs({
    required this.controller,
    required this.activeLabel,
    required this.pastLabel,
  });

  final TabController controller;
  final String activeLabel;
  final String pastLabel;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Container(
          height: 44,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Row(
            children: [
              Expanded(
                child: _Seg(
                  label: activeLabel,
                  selected: controller.index == 0,
                  onTap: () => controller.animateTo(0),
                ),
              ),
              Expanded(
                child: _Seg(
                  label: pastLabel,
                  selected: controller.index == 1,
                  onTap: () => controller.animateTo(1),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
