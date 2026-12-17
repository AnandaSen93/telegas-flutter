import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../home/estate_partner_home_view.dart';
import '../profile/estate_partner_profile_view.dart';
import '../earnings/estate_partner_earnings_view.dart';
import '../units/estate_partner_units_view.dart';
import 'estate_partner_menu_provider.dart';

class EstatePartnerMenuView extends StatelessWidget {
  const EstatePartnerMenuView({super.key});

  static const _tabs = [
    _EstatePartnerTab(label: 'Home', icon: Icons.home_outlined),
    _EstatePartnerTab(label: 'Estates', icon: Icons.business_outlined),
    _EstatePartnerTab(label: 'Earnings', icon: Icons.grid_view_outlined),
    _EstatePartnerTab(label: 'Profile', icon: Icons.person_outline),
  ];

  static const _backgroundColor = Color(0xFFFFF4EE);
  static const _selectedColor = Color(0xFFFF5A12);
  static const _inactiveColor = Color(0xFF7D8FA2);

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context
        .watch<EstatePartnerMenuProvider>()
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
          backgroundColor: _backgroundColor,
          body: selectedIndex == 0
              ? const EstatePartnerHomeView()
              : selectedIndex == 1
              ? const EstatePartnerUnitsView()
              : selectedIndex == 2
              ? const EstatePartnerEarningsView()
              : selectedIndex == 3
              ? const EstatePartnerProfileView()
              : const SafeArea(child: SizedBox.expand()),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(22, 0, 22, 18),
            child: Container(
              height: 70,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  for (var index = 0; index < _tabs.length; index++)
                    Expanded(
                      child: _EstatePartnerNavigationItem(
                        key: Key('estate-partner-menu-tab-$index'),
                        tab: _tabs[index],
                        selected: index == selectedIndex,
                        selectedColor: _selectedColor,
                        inactiveColor: _inactiveColor,
                        onTap: () => context
                            .read<EstatePartnerMenuProvider>()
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

class _EstatePartnerNavigationItem extends StatelessWidget {
  const _EstatePartnerNavigationItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.selectedColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final _EstatePartnerTab tab;
  final bool selected;
  final Color selectedColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : inactiveColor;

    return Material(
      color: selected ? selectedColor : Colors.transparent,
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
              Icon(tab.icon, color: color, size: 29),
              const SizedBox(height: 3),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstatePartnerTab {
  const _EstatePartnerTab({required this.label, required this.icon});

  final String label;
  final IconData icon;
}
