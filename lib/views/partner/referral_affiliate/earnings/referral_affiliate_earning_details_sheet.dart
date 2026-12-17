import 'package:flutter/material.dart';

import '../../../../shared/theme/app_design.dart';
import 'referral_affiliate_earnings_provider.dart';

import '../../../../shared/theme/app_design.dart';

class ReferralAffiliateEarningDetailsSheet extends StatelessWidget {
  const ReferralAffiliateEarningDetailsSheet({
    super.key,
    required this.earning,
  });

  final ReferralAffiliateEarning earning;

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _blue = Color(0xFF0690D1);
  static const _navy = Color(0xFF16436C);

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.82),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFFF4F8FB),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildAmountCard(),
                      const SizedBox(height: 16),
                      const Text(
                        'Transaction information',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2ECF3)),
                        ),
                        child: Column(
                          children: [
                            _DetailRow(
                              label: 'Type',
                              value:
                                  earning.type ==
                                      AffiliateEarningType.commission
                                  ? 'Commission'
                                  : 'Settlement',
                              icon: Icons.category_outlined,
                            ),
                            _DetailRow(
                              label: 'Description',
                              value: earning.title,
                              icon: Icons.description_outlined,
                            ),
                            if (earning.customerReference case final reference?)
                              _DetailRow(
                                label: 'Customer reference',
                                value: reference,
                                icon: Icons.person_outline,
                              ),
                            _DetailRow(
                              label: 'Earning reference',
                              value: earning.reference,
                              icon: Icons.tag_outlined,
                            ),
                            _DetailRow(
                              label: 'Date',
                              value: earning.date,
                              icon: Icons.calendar_today_outlined,
                              isLast: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 38,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFD4E0E9),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Earning Details',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFontFamily,
                    color: _ink,
                    fontFamily: AppTypography.headingFontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                key: const Key('affiliate-earning-details-close'),
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: _muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAmountCard() {
    final statusColor = switch (earning.status.toLowerCase()) {
      'paid' || 'total' => const Color(0xFFDBF5EA),
      _ => const Color(0xFFFFE9DF),
    };
    final statusTextColor = switch (earning.status.toLowerCase()) {
      'paid' || 'total' => const Color(0xFF208B61),
      _ => const Color(0xFFE45B1A),
    };

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_navy, _blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AMOUNT',
                  style: TextStyle(
                    color: Color(0xFFD2E7F5),
                    fontSize: 11,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  earning.amount,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: AppTypography.headingFontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              earning.status,
              style: TextStyle(
                color: statusTextColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isLast = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool isLast;

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _blue = Color(0xFF0690D1);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFE8EFF4))),
      ),
      child: Row(
        children: [
          Icon(icon, color: _blue, size: 19),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
