import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_provider.dart';
import 'estate_partner_earnings_api.dart';
import 'estate_partner_earnings_provider.dart';

class EstatePartnerEarningsView extends StatefulWidget {
  const EstatePartnerEarningsView({super.key});

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);

  @override
  State<EstatePartnerEarningsView> createState() =>
      _EstatePartnerEarningsViewState();
}

class _EstatePartnerEarningsViewState extends State<EstatePartnerEarningsView> {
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
    final provider = context.watch<EstatePartnerEarningsProvider>();
    final earnings = provider.visibleEarnings;

    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('estate-partner-earnings-scroll'),
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Earnings',
              style: TextStyle(
                fontFamily: AppTypography.headingFontFamily,
                color: EstatePartnerEarningsView._ink,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Review your commissions and offline settlement history.',
              style: TextStyle(
                color: EstatePartnerEarningsView._muted,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Total commission',
                    amount: provider.totalCommission,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryCard(
                    label: 'Pending settlement',
                    amount: provider.pendingSettlement,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            /*
              // 4th Dec 2026 hide after team discussion
              Container(
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    for (final filter in EstateEarningsFilter.values)
                      Expanded(
                        child: _FilterChip(
                          key: Key('estate-earnings-filter-${filter.name}'),
                          label: switch (filter) {
                            EstateEarningsFilter.all => 'All',
                            EstateEarningsFilter.commissions => 'Commissions',
                            EstateEarningsFilter.settlements => 'Settlements',
                          },
                          selected: provider.selectedFilter == filter,
                          onTap: () => provider.selectFilter(filter),
                        ),
                      ),
                  ],
                ),
              ),
            */
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: TextFormField(
                key: const Key('estate-earnings-search'),
                initialValue: provider.searchQuery,
                onChanged: provider.setSearchQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search reference, customer or status',
                  hintStyle: const TextStyle(
                    color: EstatePartnerEarningsView._muted,
                    fontSize: 12,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: EstatePartnerEarningsView._muted,
                    size: 21,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 42,
                    minHeight: 48,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(
                    key: Key('estate-earnings-loading'),
                  ),
                ),
              )
            else if (provider.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Text(
                      provider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: EstatePartnerEarningsView._muted,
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
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'No earnings match your search.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: EstatePartnerEarningsView._muted,
                    fontSize: 14,
                  ),
                ),
              )
            else
              for (var index = 0; index < earnings.length; index++) ...[
                _EarningCard(
                  key: Key(
                    'estate-earning-${earnings[index].reference}-$index',
                  ),
                  earning: earnings[index],
                  onTap: () => _showMessage(
                    context,
                    'Earning details are not connected yet.',
                  ),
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
      context.read<EstatePartnerEarningsProvider>().loadEarnings(
        context.read<EstatePartnerEarningsApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
      ),
    );
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFF0EAE6)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF61666C), fontSize: 12),
          ),
          const SizedBox(height: 5),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF1F3448),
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
      color: selected ? const Color(0xFFFF5A12) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF1F3448),
                  fontSize: 13,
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

  final EstatePartnerEarning earning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCommission = earning.type == EstateEarningType.commission;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 100,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3EE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isCommission
                        ? Icons.link_outlined
                        : Icons.account_balance_wallet_outlined,
                    color: const Color(0xFFFF5A12),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              earning.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF1F3448),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (earning.unit != null) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 5),
                              child: Icon(
                                Icons.circle,
                                color: Color(0xFFFF5A12),
                                size: 6,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                earning.unit!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF1F3448),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${earning.reference} · ${earning.date}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF78899A),
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${earning.amount}  •  ${earning.status}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF555A60),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF1F3448),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
