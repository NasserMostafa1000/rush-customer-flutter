import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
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

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: const Color(0xFFF8FBF6),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 40),
                child: RushPageChrome(
                  title: l10n.myOrders,
                  subtitle: l10n.ordersSubtitle,
                  onBack: () => context.go(RoutePaths.home),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: _OrdersSearchField(
              controller: _searchCtrl,
              hint: l10n.search,
              onChanged: (v) => setState(() => _search = v.trim()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
            child: _OrdersSegmentTabs(
              controller: _tabs,
              activeLabel: l10n.activeTab,
              pastLabel: l10n.historyTab,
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
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: Color(0xFF6B9608)),
    );
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        cursorColor: AppColors.primary,
        style: const TextStyle(fontSize: 17, color: Color(0xFF171717)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF898989),
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(start: 19, end: 8),
            child: SvgPicture.asset(
              'assets/figma/search.svg',
              width: 24,
              height: 24,
            ),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 51, minHeight: 24),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: EdgeInsets.zero,
          enabledBorder: border,
          focusedBorder: border,
          border: border,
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
          height: 48,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FBF6),
            borderRadius: BorderRadius.circular(64),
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
              Container(width: 1.5, height: 18, color: const Color(0xFF171717)),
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
