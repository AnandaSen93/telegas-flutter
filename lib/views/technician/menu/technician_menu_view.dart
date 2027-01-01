import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../history/technician_history_view.dart';
import '../history/technician_history_api.dart';
import '../home/technician_home_view.dart';
import '../jobs/technician_jobs_provider.dart';
import '../jobs/technician_jobs_view.dart';
import '../jobs/technician_orders_api.dart';
import '../profile/technician_profile_view.dart';
import '../shared/technician_widgets.dart';
import 'technician_menu_provider.dart';

class TechnicianMenuView extends StatelessWidget {
  const TechnicianMenuView({super.key});

  static const _tabs = [
    _TechnicianTab(label: 'Home', icon: Icons.home_outlined),
    _TechnicianTab(label: 'My Jobs', icon: Icons.work_outline),
    _TechnicianTab(label: 'History', icon: Icons.history),
    _TechnicianTab(label: 'Profile', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedTab = context.watch<TechnicianMenuProvider>().selectedTab;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        key: const Key('technician-menu'),
        backgroundColor: TechnicianColors.background,
        body: switch (selectedTab) {
          0 => const TechnicianHomeView(),
          1 => const TechnicianJobsView(),
          2 => const TechnicianHistoryView(),
          3 => const TechnicianProfileView(),
          _ => const SizedBox.expand(),
        },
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
                    child: _TechnicianNavigationItem(
                      key: Key('technician-menu-tab-$index'),
                      tab: _tabs[index],
                      selected: index == selectedTab,
                      onTap: () {
                        if (index == selectedTab) return;
                        context.read<TechnicianMenuProvider>().selectTab(index);
                        _loadSelectedTechnicianPage(context, index);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _loadSelectedTechnicianPage(BuildContext context, int index) {
  final authSession = context.read<AuthSessionProvider>();
  final provider = context.read<TechnicianJobsProvider>();
  final accessToken = authSession.accessToken;

  if (index == 1) {
    unawaited(
      provider.loadOrders(
        context.read<TechnicianOrdersApi>(),
        accessToken: accessToken,
        forceReload: true,
      ),
    );
  } else if (index == 2) {
    unawaited(
      provider.loadHistory(
        context.read<TechnicianHistoryApi>(),
        accessToken: accessToken,
        forceReload: true,
      ),
    );
  }
}

class _TechnicianNavigationItem extends StatelessWidget {
  const _TechnicianNavigationItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _TechnicianTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : TechnicianColors.muted;
    return Material(
      color: selected ? AppColors.brightBlue : Colors.transparent,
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

class _TechnicianTab {
  const _TechnicianTab({required this.label, required this.icon});

  final String label;
  final IconData icon;
}
