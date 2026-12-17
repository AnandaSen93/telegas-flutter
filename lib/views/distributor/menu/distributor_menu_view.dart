import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../home/distributor_home_view.dart';
import '../jobs/distributor_jobs_view.dart';
import '../orders/distributor_orders_view.dart';
import '../profile/distributor_profile_view.dart';
import 'distributor_menu_provider.dart';

class DistributorMenuView extends StatelessWidget {
  const DistributorMenuView({super.key});

  static const _background = Color(0xFFFBF5E9);
  static const _inactive = Color(0xFF78899A);
  static const _tabs = [
    _DistributorTab(label: 'Home', icon: Icons.home_outlined),
    _DistributorTab(label: 'Orders', icon: Icons.shopping_bag_outlined),
    _DistributorTab(label: 'Jobs', icon: Icons.work_outline),
    _DistributorTab(label: 'Profile', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context
        .watch<DistributorMenuProvider>()
        .selectedIndex;

    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          key: const Key('distributor-menu'),
          backgroundColor: _background,
          body: selectedIndex == 0
              ? const DistributorHomeView()
              : selectedIndex == 1
              ? const DistributorOrdersView()
              : selectedIndex == 2
              ? const DistributorJobsView()
              : selectedIndex == 3
              ? const DistributorProfileView()
              : const SafeArea(bottom: false, child: SizedBox.expand()),
          bottomNavigationBar: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(22, 0, 22, 16),
            child: Container(
              height: 70,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  for (var index = 0; index < _tabs.length; index++)
                    Expanded(
                      child: _DistributorNavigationItem(
                        key: Key('distributor-menu-tab-$index'),
                        tab: _tabs[index],
                        selected: index == selectedIndex,
                        onTap: () => context
                            .read<DistributorMenuProvider>()
                            .selectTab(index),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DistributorNavigationItem extends StatelessWidget {
  const _DistributorNavigationItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _DistributorTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : DistributorMenuView._inactive;

    return Material(
      color: selected ? AppColors.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Semantics(
          button: true,
          selected: selected,
          label: tab.label,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(tab.icon, color: color, size: 26),
              const SizedBox(height: 2),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DistributorTab {
  const _DistributorTab({required this.label, required this.icon});

  final String label;
  final IconData icon;
}
