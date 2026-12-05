import 'package:flutter/material.dart';

import '../home/referral_affiliate_home_provider.dart';

class ReferralAffiliateReferralCard extends StatelessWidget {
  const ReferralAffiliateReferralCard({super.key, required this.referral});

  final ReferralAffiliateRecord referral;

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);

  @override
  Widget build(BuildContext context) {
    final pending = referral.status == ReferralStatus.pending;
    final statusColor = pending
        ? const Color(0xFFFF5C18)
        : const Color(0xFF8797A5);
    final statusBackground = pending
        ? const Color(0xFFFFEEE7)
        : const Color(0xFFEEF5FA);
    final avatarColor = pending
        ? const Color(0xFFFFE6DA)
        : const Color(0xFFEAF4FC);
    final avatarTextColor = pending
        ? const Color(0xFFE79672)
        : const Color(0xFF85A4BD);

    return Container(
      key: Key(
        'affiliate-referral-${referral.reference.toLowerCase().replaceAll(' ', '-')}',
      ),
      constraints: const BoxConstraints(minHeight: 94),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        border: Border.all(color: const Color(0xFFD7E7F2)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: avatarColor,
            child: Text(
              referral.initials,
              style: TextStyle(
                color: avatarTextColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  referral.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  referral.reference,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      pending ? 'Pending' : 'In Progress',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (referral.amount case final amount?) ...[
                const SizedBox(height: 5),
                Text(
                  amount,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
