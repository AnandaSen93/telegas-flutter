import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_provider.dart';
import '../notifications/referral_affiliate_notifications_provider.dart';
import '../notifications/referral_affiliate_notifications_view.dart';
import '../referrals/referral_affiliate_referrals_view.dart';
import 'referral_affiliate_home_api.dart';
import 'referral_affiliate_home_provider.dart';
import '../widgets/referral_affiliate_referral_card.dart';

class ReferralAffiliateHomeView extends StatefulWidget {
  const ReferralAffiliateHomeView({super.key});

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);

  @override
  State<ReferralAffiliateHomeView> createState() =>
      _ReferralAffiliateHomeViewState();
}

class _ReferralAffiliateHomeViewState extends State<ReferralAffiliateHomeView> {
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        context.read<ReferralAffiliateHomeProvider>().loadHomepage(
          context.read<ReferralAffiliateHomeApi>(),
          accessToken: context.read<AuthSessionProvider>().accessToken,
          forceReload: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReferralAffiliateHomeProvider>();
    final unreadCount = context
        .watch<ReferralAffiliateNotificationsProvider>()
        .unreadCount;
    final homepage = provider.homepage;
    final userName = context.read<AuthSessionProvider>().user?.name ?? '';

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: _DashboardHeader(
              date: _formattedToday(),
              userName: userName,
              unreadCount: unreadCount,
              onNotifications: () => _openNotifications(context),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: Divider(height: 1, color: Color(0xFFBEC9D3)),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: const Key('referral-affiliate-home-scroll'),
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Referral Affiliate',
                    style: TextStyle(
                      fontFamily: AppTypography.headingFontFamily,
                      color: ReferralAffiliateHomeView._ink,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (homepage == null && provider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(
                          key: Key('affiliate-home-loading'),
                        ),
                      ),
                    )
                  else if (homepage == null && provider.error != null)
                    _HomepageError(
                      message: provider.error!,
                      onRetry: () => _reloadHomepage(context),
                    )
                  else ...[
                    _BalanceCard(
                      availableBalance: provider.availableBalance,
                      pendingBalance: 'GH¢ 0.00',
                      onRequestSettlement: () => _showMessage(
                        context,
                        'Settlement requests are not connected yet.',
                      ),
                    ),
                    const SizedBox(height: 22),
                    _ReferralStats(totalReferrals: provider.totalReferrals),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Your referral code',
                            style: TextStyle(
                              fontFamily: AppTypography.headingFontFamily,
                              color: ReferralAffiliateHomeView._ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const Key('affiliate-copy-code'),
                          onPressed: provider.referralCode.isEmpty
                              ? null
                              : () => _copyReferralCode(context, provider),
                          style: TextButton.styleFrom(
                            foregroundColor: ReferralAffiliateHomeView._ink,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Copy',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _ReferralCodeCard(
                      code: provider.referralCode,
                      onCopy: () => _copyReferralCode(context, provider),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Recent referrals',
                            style: TextStyle(
                              fontFamily: AppTypography.headingFontFamily,
                              color: ReferralAffiliateHomeView._ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const Key('affiliate-referrals-view-all'),
                          onPressed: () => _openReferralList(
                            context,
                            provider.recentReferrals,
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: ReferralAffiliateHomeView._ink,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'View all',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (
                      var index = 0;
                      index < provider.recentReferrals.length;
                      index++
                    ) ...[
                      ReferralAffiliateReferralCard(
                        referral: provider.recentReferrals[index],
                      ),
                      if (index != provider.recentReferrals.length - 1)
                        const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formattedToday() {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final now = DateTime.now();
    final suffix = switch (now.day % 100) {
      11 || 12 || 13 => 'th',
      _ => switch (now.day % 10) {
        1 => 'st',
        2 => 'nd',
        3 => 'rd',
        _ => 'th',
      },
    };

    return '${weekdays[now.weekday - 1]}, ${now.day}$suffix '
        '${months[now.month - 1]}';
  }

  static Future<void> _copyReferralCode(
    BuildContext context,
    ReferralAffiliateHomeProvider provider,
  ) async {
    await Clipboard.setData(ClipboardData(text: provider.referralCode));
    if (!context.mounted) {
      return;
    }

    _showMessage(context, 'Referral code copied.');
  }

  static void _reloadHomepage(BuildContext context) {
    unawaited(
      context.read<ReferralAffiliateHomeProvider>().loadHomepage(
        context.read<ReferralAffiliateHomeApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
        forceReload: true,
      ),
    );
  }

  static void _openNotifications(BuildContext context) {
    final notificationsProvider = context
        .read<ReferralAffiliateNotificationsProvider>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: notificationsProvider,
          child: const ReferralAffiliateNotificationsView(),
        ),
      ),
    );
  }

  static void _openReferralList(
    BuildContext context,
    List<ReferralAffiliateRecord> referrals,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ReferralAffiliateReferralsView(referrals: referrals),
      ),
    );
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.date,
    required this.userName,
    required this.unreadCount,
    required this.onNotifications,
  });

  final String date;
  final String userName;
  final int unreadCount;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 27,
          backgroundColor: Color(0xFFE2ECF6),
          child: Text(
            'JM',
            style: TextStyle(
              color: Color(0xFF53728D),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ReferralAffiliateHomeView._muted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                userName.trim().isEmpty
                    ? 'Good Morning'
                    : 'Good Morning, ${userName.trim()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTypography.headingFontFamily,
                  color: ReferralAffiliateHomeView._ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 43,
          height: 45,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                key: const Key('affiliate-notifications'),
                tooltip: 'Notifications',
                onPressed: onNotifications,
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.notifications_none_outlined,
                  color: ReferralAffiliateHomeView._ink,
                  size: 31,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: -1,
                  top: -1,
                  child: Container(
                    key: const Key('affiliate-notification-unread-count'),
                    width: 19,
                    height: 19,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE64D43),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomepageError extends StatelessWidget {
  const _HomepageError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('affiliate-home-error'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EDF3)),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF78899A)),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.availableBalance,
    required this.pendingBalance,
    required this.onRequestSettlement,
  });

  final String availableBalance;
  final String pendingBalance;
  final VoidCallback onRequestSettlement;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        key: const Key('affiliate-balance-card'),
        height: 154,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF13527A), Color(0xFF168BD0)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(right: -22, top: 50, child: _balanceBubble(92, 0.08)),
            Positioned(left: 128, bottom: -34, child: _balanceBubble(82, 0.06)),
            const Positioned(right: 110, top: 5, child: _GoldCoin(size: 28)),
            const Positioned(right: 20, top: 31, child: _GoldCoin(size: 39)),
            const Positioned(left: -7, top: 25, child: _GoldCoin(size: 31)),
            const Positioned(left: 170, bottom: 5, child: _GoldCoin(size: 22)),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 17, 18, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AVAILABLE BALANCE',
                              style: TextStyle(
                                color: Color(0xFFB5D2E8),
                                fontSize: 11,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              availableBalance,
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
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: .3),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pending: $pendingBalance',
                          style: const TextStyle(
                            color: Color(0xFFB5D2E8),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      /*
                        // 4th Dec 2026 hide after team discussion
                        FilledButton(
                          key: const Key('affiliate-request-settlement'),
                          onPressed: onRequestSettlement,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFF5C18),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: const Text(
                            'Request settlement',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      */
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _balanceBubble(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: opacity),
      shape: BoxShape.circle,
    ),
  );
}

class _GoldCoin extends StatelessWidget {
  const _GoldCoin({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE25A), Color(0xFFF49A00)],
        ),
        border: Border.all(color: const Color(0xFFFFD94B), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D001F38),
            blurRadius: 4,
            offset: Offset(1, 2),
          ),
        ],
      ),
      child: Text(
        '₵',
        style: TextStyle(
          color: const Color(0xFFD57A00),
          fontSize: size * 0.53,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ReferralStats extends StatelessWidget {
  const _ReferralStats({required this.totalReferrals});

  final int totalReferrals;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF16436C);
    const muted = Color(0xFF7C8A98);

    return Container(
      key: const Key('affiliate-referral-stats'),
      height: 88,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6EDF3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A173550),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FA),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.people_alt_outlined,
              color: Color(0xFF168BD0),
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$totalReferrals',
                  style: const TextStyle(
                    color: accent,
                    fontFamily: AppTypography.headingFontFamily,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Total referrals',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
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

class _ReferralCodeCard extends StatelessWidget {
  const _ReferralCodeCard({required this.code, required this.onCopy});

  final String code;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('affiliate-referral-code-card'),
      padding: const EdgeInsets.fromLTRB(19, 16, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TELEGAS PARTNER CODE',
                  style: TextStyle(
                    color: Color(0xFF8895A1),
                    fontSize: 11,
                    letterSpacing: .2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  code,
                  style: const TextStyle(
                    color: Color(0xFFFF5C18),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Use during customer registration',
                  style: TextStyle(color: Color(0xFF7C8A98), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: const Color(0xFFFF5C18),
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              key: const Key('affiliate-copy-code-button'),
              onTap: onCopy,
              borderRadius: BorderRadius.circular(13),
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.link, color: Colors.white, size: 25),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
