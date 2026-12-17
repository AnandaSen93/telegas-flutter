import 'package:flutter/material.dart';

import '../../../../shared/theme/app_design.dart';
import '../home/referral_affiliate_home_provider.dart';
import '../widgets/referral_affiliate_referral_card.dart';

import '../../../../shared/theme/app_design.dart';

class ReferralAffiliateReferralsView extends StatelessWidget {
  const ReferralAffiliateReferralsView({super.key, required this.referrals});

  final List<ReferralAffiliateRecord> referrals;

  static const _background = Color(0xFFF0F6FC);
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _blue = Color(0xFF0690D1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 18, 12),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const Key('affiliate-referrals-back'),
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: _ink,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All Referrals',
                          style: TextStyle(
                            fontFamily: AppTypography.headingFontFamily,
                            color: _ink,
                            fontFamily: AppTypography.headingFontFamily,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Your referral activity',
                          style: TextStyle(color: _muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.people_alt_outlined,
                          color: _blue,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${referrals.length}',
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: referrals.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.group_add_outlined,
                              color: _blue,
                              size: 44,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No referrals yet',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Your referred customers will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: _muted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      key: const Key('affiliate-referrals-list'),
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                      itemCount: referrals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          ReferralAffiliateReferralCard(
                            referral: referrals[index],
                          ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
