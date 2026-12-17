import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../shared/theme/app_design.dart';
import 'estate/home/estate_partner_home_provider.dart';
import 'estate/earnings/estate_partner_earnings_provider.dart';
import 'estate/menu/estate_partner_menu_provider.dart';
import 'estate/menu/estate_partner_menu_view.dart';
import 'estate/notifications/estate_partner_notifications_provider.dart';
import 'estate/profile/estate_partner_profile_provider.dart';
import 'estate/units/estate_partner_units_provider.dart';
import 'referral_affiliate/customers/referral_affiliate_customers_provider.dart';
import 'referral_affiliate/earnings/referral_affiliate_earnings_provider.dart';
import 'referral_affiliate/home/referral_affiliate_home_provider.dart';
import 'referral_affiliate/menu/referral_affiliate_menu_provider.dart';
import 'referral_affiliate/menu/referral_affiliate_menu_view.dart';
import 'referral_affiliate/notifications/referral_affiliate_notifications_provider.dart';
import 'referral_affiliate/profile/referral_affiliate_profile_provider.dart';

class PartnerLandingView extends StatelessWidget {
  const PartnerLandingView({super.key});

  static const _options = [
    _PartnerOption(
      title: 'Referral Affiliate',
      description: 'Track referrals and earnings.',
      icon: Icons.link,
      iconColor: Color(0xFF4A91C7),
      iconBackground: Color(0xFFEAF4FF),
    ),
    _PartnerOption(
      title: 'Estate Partner',
      description: 'Manage estates and referrals.',
      icon: Icons.apartment_outlined,
      iconColor: Color(0xFFE8894D),
      iconBackground: Color(0xFFFFF1E8),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _backgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 18, 12, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Material(
                        color: AppColors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          key: const Key('partner-back'),
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Color(0xFF40536A),
                            size: 17,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 27),
                    const Text(
                      'Referral Affiliate &\nEstate Partner',
                      style: TextStyle(
                        fontFamily: AppTypography.headingFontFamily,
                        color: Color(0xFF233449),
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 26,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Referrals, earnings and estates',
                      style: TextStyle(color: Color(0xFF718096), fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    for (var index = 0; index < _options.length; index++) ...[
                      _PartnerOptionCard(
                        option: _options[index],
                        onTap: () => _openOption(context, _options[index]),
                      ),
                      if (index != _options.length - 1)
                        const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openOption(BuildContext context, _PartnerOption option) {
    if (option.title == 'Referral Affiliate') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => ReferralAffiliateNotificationsProvider(),
            child: ChangeNotifierProvider(
              create: (_) => ReferralAffiliateMenuProvider(),
              child: Provider(
                create: (_) => const ReferralAffiliateHomeProvider(),
                child: ChangeNotifierProvider(
                  create: (_) => ReferralAffiliateCustomersProvider(),
                  child: ChangeNotifierProvider(
                    create: (_) => ReferralAffiliateEarningsProvider(),
                    child: ChangeNotifierProvider(
                      create: (_) => ReferralAffiliateProfileProvider(),
                      child: const ReferralAffiliateMenuView(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => EstatePartnerMenuProvider(),
          child: Provider(
            create: (_) => const EstatePartnerHomeProvider(),
            child: ChangeNotifierProvider(
              create: (_) => EstatePartnerProfileProvider(),
              child: ChangeNotifierProvider(
                create: (_) => EstatePartnerNotificationsProvider(),
                child: ChangeNotifierProvider(
                  create: (_) => EstatePartnerUnitsProvider(),
                  child: ChangeNotifierProvider(
                    create: (_) => EstatePartnerEarningsProvider(),
                    child: const EstatePartnerMenuView(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PartnerOptionCard extends StatelessWidget {
  const _PartnerOptionCard({required this.option, required this.onTap});

  final _PartnerOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        key: Key(
          'partner-option-${option.title.toLowerCase().replaceAll(' ', '-')}',
        ),
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: option.iconBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(option.icon, color: option.iconColor, size: 21),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title,
                        style: const TextStyle(
                          color: Color(0xFF26384B),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        option.description,
                        style: const TextStyle(
                          color: Color(0xFF7C8795),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 22,
                  color: Color(0xFF303A46),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PartnerOption {
  const _PartnerOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
}

const _backgroundColor = Color(0xFFF0F4FD);
