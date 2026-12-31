import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_provider.dart';
import '../customers/estate_partner_add_customer_view.dart';
import '../notifications/estate_partner_notifications_provider.dart';
import '../notifications/estate_partner_notifications_view.dart';
import '../profile/estate_partner_profile_provider.dart';
import '../units/estate_partner_add_unit_view.dart';
import '../units/estate_partner_units_provider.dart';
import 'estate_partner_home_api.dart';
import 'estate_partner_home_provider.dart';

class EstatePartnerHomeView extends StatefulWidget {
  const EstatePartnerHomeView({super.key});

  @override
  State<EstatePartnerHomeView> createState() => _EstatePartnerHomeViewState();
}

class _EstatePartnerHomeViewState extends State<EstatePartnerHomeView> {
  static const _ink = Color(0xFF1F3448);
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        context.read<EstatePartnerHomeProvider>().loadHomepage(
          context.read<EstatePartnerHomeApi>(),
          accessToken: context.read<AuthSessionProvider>().accessToken,
          forceReload: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<EstatePartnerHomeProvider>();
    final homepage = home.homepage;
    final unreadCount = context
        .watch<EstatePartnerNotificationsProvider>()
        .unreadCount;

    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('estate-partner-home-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DashboardHeader(
              date: home.dateLabel,
              unreadCount: unreadCount,
              onNotifications: () => _openNotifications(context),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Divider(height: 1, color: Color(0xFFD8C9C1)),
            ),
            const SizedBox(height: 12),
            const Text(
              'Estate Partner',
              style: TextStyle(
                fontFamily: AppTypography.headingFontFamily,
                color: _ink,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            if (homepage != null) ...[
              _EstateSummaryCard(latestEstate: homepage.latestEstate),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatisticCard(
                        key: const Key('estate-housing-units'),
                        icon: Icons.home_outlined,
                        value: '${homepage.totalEstateCount}',
                        label: 'Estates',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatisticCard(
                        key: const Key('estate-gas-connected'),
                        icon: Icons.local_fire_department_outlined,
                        value: '${homepage.totalIotDeviceCount}',
                        label: 'IOT Connected',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatisticCard(
                        key: const Key('estate-active-customers'),
                        icon: Icons.people_outline,
                        value: '${homepage.totalCustomerCount}',
                        label: 'Customers',
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (home.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                    key: Key('estate-home-loading'),
                  ),
                ),
              )
            else if (home.error != null)
              _HomepageError(
                message: home.error!,
                onRetry: () => _reloadHomepage(context),
              ),
            const SizedBox(height: 28),
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontFamily: AppTypography.headingFontFamily,
                color: _ink,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _QuickActionCard(
                key: const Key('estate-add-unit'),
                icon: Icons.apartment_outlined,
                title: 'Add Estate',
                detail: 'Unique Identification Number (UIN)',
                description: 'Use during customer registration',
                onTap: () => _openAddUnit(context),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _QuickActionCard(
                key: const Key('estate-add-customer'),
                icon: Icons.people_outline,
                title: 'Add Customer',
                description: 'Use during customer registration',
                onTap: () => _openAddCustomer(context),
              ),
            ),
            const SizedBox(height: 28),
            /*
              // 4th Dec 2026 hide after team discussion
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Connection overview',
                      style: TextStyle(
                        color: _ink,
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const Key('estate-view-report'),
                    onPressed: () => _showMessage(
                      context,
                      'The connection report is not connected yet.',
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: _ink,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'View Report',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: _ConnectionOverviewCard(),
              ),
            */
            // 4th Dec 2026 hide after team discussion
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /*
    // 4th Dec 2026 hide after team discussion
    static void _showMessage(BuildContext context, String message) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  */

  static void _reloadHomepage(BuildContext context) {
    unawaited(
      context.read<EstatePartnerHomeProvider>().loadHomepage(
        context.read<EstatePartnerHomeApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
        forceReload: true,
      ),
    );
  }

  static void _openAddUnit(BuildContext context) {
    final unitsProvider = context.read<EstatePartnerUnitsProvider>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: unitsProvider,
          child: const EstatePartnerAddUnitView(),
        ),
      ),
    );
  }

  static void _openAddCustomer(BuildContext context) {
    final profile = context.read<EstatePartnerProfileProvider>();
    final latestEstate = context
        .read<EstatePartnerHomeProvider>()
        .homepage
        ?.latestEstate;
    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EstatePartnerAddCustomerView(
          estateName: latestEstate?.estateName ?? profile.estateName,
          estateCode: latestEstate?.estateCode ?? profile.estateCode,
          estateRegion: latestEstate?.location ?? profile.estateRegion,
          estateId: latestEstate?.id,
        ),
      ),
    );
  }

  static void _openNotifications(BuildContext context) {
    final notifications = context.read<EstatePartnerNotificationsProvider>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: notifications,
          child: const EstatePartnerNotificationsView(),
        ),
      ),
    );
  }
}

class _HomepageError extends StatelessWidget {
  const _HomepageError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.date,
    required this.unreadCount,
    required this.onNotifications,
  });

  final String date;
  final int unreadCount;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 32,
          backgroundColor: Color(0xFFFFD8C6),
          child: Text(
            'JM',
            style: TextStyle(
              color: Color(0xFFFF5A12),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: const TextStyle(color: Color(0xFF5F6872), fontSize: 14),
              ),
              const SizedBox(height: 2),
              const Text(
                'Good Morning',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.headingFontFamily,
                  color: Color(0xFF1F3448),
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              key: const Key('estate-notifications'),
              onPressed: onNotifications,
              icon: const Icon(
                Icons.notifications_none_outlined,
                color: Color(0xFF1F3448),
                size: 31,
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 2,
                top: 0,
                child: Container(
                  key: const Key('estate-notification-unread-count'),
                  width: 21,
                  height: 21,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF5A12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _EstateSummaryCard extends StatelessWidget {
  const _EstateSummaryCard({required this.latestEstate});

  final EstateManagerLatestEstate? latestEstate;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('estate-summary-card'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF7628), Color(0xFFF35B10), Color(0xFFD94300)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                child: const Icon(
                  Icons.apartment_outlined,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'LATEST ESTATE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      latestEstate?.estateName ?? 'No estates yet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      latestEstate == null
                          ? 'Add an estate to get started'
                          : '${latestEstate!.estateCode} · '
                                '${latestEstate!.location}',
                      style: const TextStyle(
                        color: Color(0xFFFFE6D9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          /*
            // 4th Dec 2026 hide after team discussion
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, color: Color(0x66FFFFFF)),
            ),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Occupancy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '${(home.occupancyRate * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: home.occupancyRate,
                minHeight: 5,
                backgroundColor: Colors.white.withValues(alpha: 0.35),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${EstatePartnerHomeProvider.occupiedUnits} of '
              '${EstatePartnerHomeProvider.housingUnits} estates occupied',
              style: const TextStyle(color: Color(0xFFFFE6D9), fontSize: 12),
            ),
          */
          // 4th Dec 2026 hide after team discussion
        ],
      ),
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFFF5A12), size: 26),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF1F3448),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(color: Color(0xFF78899A), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 88,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD9C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: const Color(0xFFFF5A12), size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFFF5A12),
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (detail != null) ...[
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                detail!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF78899A),
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF78899A),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFFFF5A12),
                  size: 25,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*
// 4th Dec 2026 hide after team discussion
class _ConnectionOverviewCard extends StatelessWidget {
  const _ConnectionOverviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('estate-connection-overview'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          _ConnectionProgressRow(
            label: 'Connected',
            value: EstatePartnerHomeProvider.gasConnected,
            color: Color(0xFFFF5A12),
          ),
          SizedBox(height: 14),
          _ConnectionProgressRow(
            label: 'Installed',
            value: EstatePartnerHomeProvider.installedUnits,
            color: Color(0xFF0797D5),
          ),
          SizedBox(height: 14),
          _ConnectionProgressRow(
            label: 'Not connected',
            value: EstatePartnerHomeProvider.notConnectedUnits,
            color: Color(0xFFFFB31A),
          ),
        ],
      ),
    );
  }
}

class _ConnectionProgressRow extends StatelessWidget {
  const _ConnectionProgressRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF1F3448),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$value',
              style: const TextStyle(
                color: Color(0xFF1F3448),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value / EstatePartnerHomeProvider.housingUnits,
            minHeight: 7,
            backgroundColor: const Color(0xFFF0EAE6),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
*/
