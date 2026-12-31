import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_provider.dart';
import 'referral_affiliate_earning_details_sheet.dart';
import 'referral_affiliate_earnings_api.dart';
import 'referral_affiliate_earnings_provider.dart';

class ReferralAffiliateEarningsView extends StatefulWidget {
  const ReferralAffiliateEarningsView({super.key});

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _blue = Color(0xFF0690D1);

  @override
  State<ReferralAffiliateEarningsView> createState() =>
      _ReferralAffiliateEarningsViewState();
}

class _ReferralAffiliateEarningsViewState
    extends State<ReferralAffiliateEarningsView> {
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reload(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReferralAffiliateEarningsProvider>();
    final earnings = provider.visibleEarnings;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Earnings',
              style: TextStyle(
                fontFamily: AppTypography.headingFontFamily,
                color: ReferralAffiliateEarningsView._ink,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Review your commissions and offline settlement history.',
              style: TextStyle(color: Color(0xFF5F6872), fontSize: 14),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Total commission',
                    amount: provider.totalCommission,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: _SummaryCard(
                    label: 'Pending settlement',
                    amount: provider.pendingSettlement,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 19),
            /*
              // 4th Dec 2026 hide after team discussion
              Container(
                height: 52,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    for (final filter in AffiliateEarningsFilter.values)
                      Expanded(
                        child: _FilterChip(
                          key: Key('affiliate-earnings-filter-${filter.name}'),
                          label: switch (filter) {
                            AffiliateEarningsFilter.all => 'All',
                            AffiliateEarningsFilter.commissions => 'Commissions',
                            AffiliateEarningsFilter.settlements => 'Settlements',
                          },
                          selected: provider.selectedFilter == filter,
                          onTap: () => provider.selectFilter(filter),
                        ),
                      ),
                  ],
                ),
              ),
            */
            const SizedBox(height: 12),
            Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: TextFormField(
                key: const Key('affiliate-earnings-search'),
                initialValue: provider.searchQuery,
                onChanged: provider.setSearchQuery,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search reference, customer or status',
                  hintStyle: TextStyle(
                    color: ReferralAffiliateEarningsView._muted,
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: ReferralAffiliateEarningsView._muted,
                    size: 29,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 17),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: CircularProgressIndicator(
                    key: Key('affiliate-earnings-loading'),
                  ),
                ),
              )
            else if (provider.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  children: [
                    Text(
                      provider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ReferralAffiliateEarningsView._muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _reload(context),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            else if (earnings.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  'No earnings match your search.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ReferralAffiliateEarningsView._muted,
                    fontSize: 14,
                  ),
                ),
              )
            else
              for (var index = 0; index < earnings.length; index++) ...[
                _EarningCard(
                  key: Key(
                    'affiliate-earning-${earnings[index].reference}-$index',
                  ),
                  earning: earnings[index],
                  onTap: () => _openEarningDetails(context, earnings[index]),
                ),
                if (index != earnings.length - 1) const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }

  static void _reload(BuildContext context) {
    unawaited(
      context.read<ReferralAffiliateEarningsProvider>().loadEarnings(
        context.read<ReferralAffiliateEarningsApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
      ),
    );
  }

  static Future<void> _openEarningDetails(
    BuildContext context,
    ReferralAffiliateEarning earning,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReferralAffiliateEarningDetailsSheet(earning: earning),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF61666C), fontSize: 13),
          ),
          const SizedBox(height: 7),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ReferralAffiliateEarningsView._ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/*
// 4th Dec 2026 hide after team discussion
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ReferralAffiliateEarningsView._navy : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : ReferralAffiliateEarningsView._ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
*/

class _EarningCard extends StatelessWidget {
  const _EarningCard({super.key, required this.earning, required this.onTap});

  final ReferralAffiliateEarning earning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCommission = earning.type == AffiliateEarningType.commission;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          constraints: const BoxConstraints(minHeight: 94),
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: const BoxDecoration(
                  color: Color(0xFFECF6FC),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCommission
                      ? Icons.link
                      : Icons.account_balance_wallet_outlined,
                  color: ReferralAffiliateEarningsView._blue,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _EarningTitle(earning: earning),
                    const SizedBox(height: 5),
                    Text(
                      '${earning.reference} · ${earning.date}',
                      style: const TextStyle(
                        color: ReferralAffiliateEarningsView._muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${earning.amount}  •  ${earning.status}',
                      style: const TextStyle(
                        color: Color(0xFF535A60),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right,
                color: ReferralAffiliateEarningsView._ink,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EarningTitle extends StatelessWidget {
  const _EarningTitle({required this.earning});

  final ReferralAffiliateEarning earning;

  @override
  Widget build(BuildContext context) {
    final customerReference = earning.customerReference;

    if (customerReference == null) {
      return Text(
        earning.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: ReferralAffiliateEarningsView._ink,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    return Text.rich(
      TextSpan(
        style: const TextStyle(
          color: ReferralAffiliateEarningsView._ink,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        children: [
          TextSpan(text: earning.title),
          const TextSpan(
            text: ' • ',
            style: TextStyle(color: ReferralAffiliateEarningsView._blue),
          ),
          TextSpan(text: customerReference),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
