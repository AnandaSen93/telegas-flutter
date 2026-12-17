import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../customers/referral_affiliate_customers_view.dart';
import '../earnings/referral_affiliate_earnings_view.dart';
import '../home/referral_affiliate_home_view.dart';
import 'referral_affiliate_menu_provider.dart';
import '../profile/referral_affiliate_profile_view.dart';

class ReferralAffiliateMenuView extends StatelessWidget {
  const ReferralAffiliateMenuView({super.key});

  static const _tabs = [
    _PartnerTab(label: 'Home', icon: Icons.home_outlined),
    _PartnerTab(label: 'Customers', icon: Icons.people_outline),
    _PartnerTab(label: 'Earnings', icon: Icons.grid_view_outlined),
    _PartnerTab(label: 'Profile', icon: Icons.person_outline),
  ];

  static const _backgroundColor = Color(0xFFF0F6FC);
  static const _selectedColor = Color(0xFF0690D1);
  static const _inactiveColor = Color(0xFF7D8FA2);

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context
        .watch<ReferralAffiliateMenuProvider>()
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
          body: switch (selectedIndex) {
            0 => const ReferralAffiliateHomeView(),
            1 => const ReferralAffiliateCustomersView(),
            2 => const ReferralAffiliateEarningsView(),
            3 => const ReferralAffiliateProfileView(),
            _ => const SizedBox.expand(),
          },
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
                      child: _PartnerNavigationItem(
                        key: Key('referral-affiliate-menu-tab-$index'),
                        tab: _tabs[index],
                        selected: index == selectedIndex,
                        selectedColor: _selectedColor,
                        inactiveColor: _inactiveColor,
                        onTap: () => context
                            .read<ReferralAffiliateMenuProvider>()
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

class _PartnerNavigationItem extends StatelessWidget {
  const _PartnerNavigationItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.selectedColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final _PartnerTab tab;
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

class _PartnerTab {
  const _PartnerTab({required this.label, required this.icon});

  final String label;
  final IconData icon;
}
