import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../../shared/models/job_status.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../notifications/distributor_notifications_provider.dart';
import '../notifications/distributor_notifications_view.dart';
import '../orders/distributor_order_assignment_sheet.dart';
import '../orders/distributor_orders_api.dart';
import '../orders/distributor_orders_provider.dart';
import '../technicians/distributor_add_technician_sheet.dart';
import '../technicians/distributor_technicians_section.dart';
import 'distributor_home_api.dart';
import 'distributor_home_provider.dart';

const _ink = Color(0xFF1F3448);
const _muted = Color(0xFF78899A);
const _orange = AppColors.accent;

class DistributorHomeView extends StatefulWidget {
  const DistributorHomeView({super.key});

  @override
  State<DistributorHomeView> createState() => _DistributorHomeViewState();
}

class _DistributorHomeViewState extends State<DistributorHomeView> {
  var _loadStarted = false;
  var _isRejectingIncomingOrder = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authSession = context.read<AuthSessionProvider>();
      unawaited(
        context.read<DistributorHomeProvider>().loadHomepage(
          context.read<DistributorHomeApi>(),
          accessToken: authSession.accessToken,
          forceReload: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = context
        .watch<DistributorNotificationsProvider>()
        .unreadCount;
    final authSession = context.watch<AuthSessionProvider>();
    final homepageProvider = context.watch<DistributorHomeProvider>();
    final homepage = homepageProvider.homepage;
    final userName = authSession.user?.name;

    return SafeArea(
      child: Column(
        children: [
          _StickyHeader(
            date: _dateLabel(DateTime.now()),
            unreadCount: unreadCount,
            userName: userName,
            onNotifications: () => _openNotifications(context),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: Divider(height: 1, color: Color(0xFFD8C9C1)),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: const Key('distributor-home-scroll'),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (homepage == null && homepageProvider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(
                          key: Key('distributor-home-loading'),
                        ),
                      ),
                    )
                  else if (homepage == null && homepageProvider.error != null)
                    _HomepageError(
                      message: homepageProvider.error!,
                      onRetry: () => _reloadHomepage(context),
                    )
                  else if (homepage != null) ...[
                    Text(
                      homepage.businessName,
                      key: const Key('distributor-business-name'),
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _MetricsGrid(homepage: homepage),
                    const SizedBox(height: 28),
                    _IncomingOrderSection(
                      order: homepage.latestUnassignedOrder,
                      onAccept: homepage.latestUnassignedOrder == null
                          ? null
                          : () => showDistributorOrderAssignmentSheet(
                              context,
                              orderId:
                                  homepage.latestUnassignedOrder!.orderNumber,
                              apiOrderId: homepage.latestUnassignedOrder!.id,
                              customerName:
                                  homepage.latestUnassignedOrder!.customerName,
                              orderSummary:
                                  homepage.latestUnassignedOrder!.summary,
                              status: _jobStatusFromDelivery(
                                homepage.latestUnassignedOrder!.deliveryStatus,
                              ),
                              deliveryDate:
                                  homepage.latestUnassignedOrder!.deliveryDate,
                              deliveryTimeSlot: homepage
                                  .latestUnassignedOrder!
                                  .deliveryTimeSlot,
                            ),
                      onReject:
                          homepage.latestUnassignedOrder == null ||
                              _isRejectingIncomingOrder
                          ? null
                          : () => _rejectIncomingOrder(
                              homepage.latestUnassignedOrder!.id,
                            ),
                    ),
                    const SizedBox(height: 28),
                  ],
                  /*
                    // 4th Dec 2026 hide after team discussion
                    const Text(
                      'Performance Today',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _PerformanceCard(),
                  */
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      key: const Key('distributor-add-technician'),
                      onPressed: () =>
                          showDistributorAddTechnicianSheet(context),
                      icon: const Icon(
                        Icons.person_add_alt_1_outlined,
                        size: 20,
                      ),
                      label: const Text(
                        'Add Technician',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const DistributorTechniciansSection(
                    key: Key('distributor-technicians-section'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _reloadHomepage(BuildContext context) {
    unawaited(
      context.read<DistributorHomeProvider>().loadHomepage(
        context.read<DistributorHomeApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
        forceReload: true,
      ),
    );
  }

  Future<void> _rejectIncomingOrder(int orderId) async {
    final accessToken = context.read<AuthSessionProvider>().accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your login session has expired. Please sign in again.',
          ),
        ),
      );
      return;
    }

    setState(() => _isRejectingIncomingOrder = true);
    try {
      await context.read<DistributorOrdersApi>().rejectOrder(
        accessToken: accessToken,
        orderId: orderId,
      );
      if (!mounted) return;

      final ordersProvider = context.read<DistributorOrdersProvider>();
      final ordersApi = context.read<DistributorOrdersApi>();
      final homepageProvider = context.read<DistributorHomeProvider>();
      final homepageApi = context.read<DistributorHomeApi>();
      unawaited(
        ordersProvider.loadPage(
          ordersApi,
          accessToken: accessToken,
          page: ordersProvider.page,
          forceReload: true,
        ),
      );
      unawaited(
        homepageProvider.loadHomepage(
          homepageApi,
          accessToken: accessToken,
          forceReload: true,
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isRejectingIncomingOrder = false);
    }
  }

  static void _openNotifications(BuildContext context) {
    final notifications = context.read<DistributorNotificationsProvider>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: notifications,
          child: const DistributorNotificationsView(),
        ),
      ),
    );
  }

  JobStatus _jobStatusFromDelivery(String status) =>
      switch (status.toUpperCase()) {
        'ACCEPTED' => JobStatus.accepted,
        'ON_THE_WAY' || 'IN_TRANSIT' => JobStatus.onTheWay,
        'COMPLETED' || 'DELIVERED' => JobStatus.completed,
        _ => JobStatus.requested,
      };

  static String _dateLabel(DateTime date) {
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
    final suffix = switch (date.day % 100) {
      11 || 12 || 13 => 'th',
      _ => switch (date.day % 10) {
        1 => 'st',
        2 => 'nd',
        3 => 'rd',
        _ => 'th',
      },
    };
    return '${weekdays[date.weekday - 1]}, ${date.day}$suffix '
        '${months[date.month - 1]}';
  }
}

class _HomepageError extends StatelessWidget {
  const _HomepageError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

String _initials(String? name) {
  if (name == null || name.isEmpty) return 'D';
  final parts = name
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.length == 1) {
    return parts.first.substring(0, 1).toUpperCase();
  }
  return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
      .toUpperCase();
}

class _StickyHeader extends StatelessWidget {
  const _StickyHeader({
    required this.date,
    required this.unreadCount,
    required this.userName,
    required this.onNotifications,
  });

  final String date;
  final int unreadCount;
  final String? userName;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final displayName = userName?.trim();
    final name = displayName == null || displayName.isEmpty
        ? null
        : displayName;
    final initials = _initials(name);

    return Padding(
      key: const Key('distributor-home-sticky-header'),
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 11),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9DF),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    color: Color(0xFF5F6872),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name == null ? 'Welcome' : 'Good Morning, $name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                key: const Key('distributor-notifications'),
                tooltip: 'Notifications',
                onPressed: onNotifications,
                icon: const Icon(
                  Icons.notifications_none_outlined,
                  color: _ink,
                  size: 27,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 0,
                  top: -1,
                  child: Container(
                    key: const Key('distributor-notification-count'),
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE94B43),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.homepage});

  final DistributorHomeData homepage;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _MetricSpec(
        keyName: 'distributor-orders-today',
        label: 'Today’s orders',
        value: homepage.todayOrderCount.toString(),
        icon: Icons.shopping_bag_outlined,
      ),
      _MetricSpec(
        keyName: 'distributor-orders-pending',
        label: 'Pending',
        value: homepage.pendingOrderCount.toString(),
        icon: Icons.access_time,
      ),
      _MetricSpec(
        keyName: 'distributor-orders-in-transit',
        label: 'In transit',
        value: homepage.inTransitOrderCount.toString(),
        icon: Icons.route_outlined,
      ),
      _MetricSpec(
        keyName: 'distributor-orders-completed',
        label: 'Completed',
        value: homepage.completedOrderCount.toString(),
        icon: Icons.check_circle_outline,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final columns = constraints.maxWidth >= 700 ? 4 : 2;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final metric in metrics)
              SizedBox(
                width: cardWidth,
                child: _MetricCard(
                  key: Key(metric.keyName),
                  label: metric.label,
                  value: metric.value,
                  icon: metric.icon,
                  compact: cardWidth < 160,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _IncomingOrderSection extends StatelessWidget {
  const _IncomingOrderSection({
    required this.order,
    required this.onAccept,
    required this.onReject,
  });

  final DistributorHomeOrder? order;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Incoming order',
                style: TextStyle(
                  fontFamily: AppTypography.headingFontFamily,
                  color: _ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (order != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: _orange, size: 8),
                    SizedBox(width: 7),
                    Text(
                      'New',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (order == null)
          Container(
            key: const Key('distributor-no-unassigned-order'),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'No unassigned orders right now.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted),
            ),
          )
        else
          _IncomingOrderCard(
            order: order!,
            onAccept: onAccept!,
            onReject: onReject,
          ),
      ],
    );
  }
}

class _MetricSpec {
  const _MetricSpec({
    required this.keyName,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String keyName;
  final String label;
  final String value;
  final IconData icon;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.compact,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 70 : 82,
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accent, size: compact ? 22 : 26),
          SizedBox(width: compact ? 6 : 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _muted, fontSize: compact ? 10 : 11),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    color: _ink,
                    fontSize: compact ? 24 : 29,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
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

class _IncomingOrderCard extends StatelessWidget {
  const _IncomingOrderCard({
    required this.order,
    required this.onAccept,
    required this.onReject,
  });

  final DistributorHomeOrder order;
  final VoidCallback onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return Container(
          key: const Key('distributor-incoming-order-card'),
          padding: EdgeInsets.all(compact ? 14 : 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(21),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _orderHeading(compact, order),
              SizedBox(height: compact ? 14 : 18),
              _OrderDetail(
                key: const Key('distributor-order-address'),
                icon: Icons.map_outlined,
                text: '${order.addressLine1}, ${order.city}',
                compact: compact,
              ),
              SizedBox(height: compact ? 10 : 13),
              _OrderDetail(
                key: const Key('distributor-order-delivery-time'),
                icon: Icons.access_time,
                text: '${order.deliveryDate} · ${order.deliveryTimeSlot}',
                compact: compact,
              ),
              SizedBox(height: compact ? 14 : 17),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('distributor-order-reject'),
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _orange,
                        side: const BorderSide(color: _orange, width: 1.2),
                        minimumSize: Size.fromHeight(compact ? 48 : 52),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        'Reject',
                        style: TextStyle(
                          fontSize: compact ? 12 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: compact ? 9 : 12),
                  Expanded(
                    child: FilledButton(
                      key: const Key('distributor-order-accept'),
                      onPressed: onAccept,
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        minimumSize: Size.fromHeight(compact ? 48 : 52),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        'Accept Order',
                        style: TextStyle(
                          fontSize: compact ? 12 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _orderHeading(bool compact, DistributorHomeOrder order) {
    final avatar = Container(
      width: compact ? 44 : 48,
      height: compact ? 44 : 48,
      decoration: const BoxDecoration(
        color: Color(0xFFFBF5E9),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.local_fire_department_outlined,
        color: _orange,
        size: compact ? 24 : 27,
      ),
    );
    final details = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            order.summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _ink,
              fontSize: compact ? 13 : 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${order.orderNumber} · ${order.customerName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _muted, fontSize: compact ? 10 : 11),
          ),
        ],
      ),
    );
    /*
      // 4th Dec 2026 hide after team discussion
      final priority = Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFDCDD),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, color: Color(0xFFEF4450), size: 7),
            SizedBox(width: 5),
            Text(
              'High',
              style: TextStyle(
                color: Color(0xFFEF4450),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    */
    return Row(
      children: [
        avatar,
        SizedBox(width: compact ? 9 : 10),
        details,
        const SizedBox(width: 6),
        Text(
          _formatOrderTotal(order),
          style: TextStyle(
            color: _ink,
            fontSize: compact ? 10 : 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  static String _formatOrderTotal(DistributorHomeOrder order) {
    final amount = order.totalAmount % 1 == 0
        ? order.totalAmount.toStringAsFixed(0)
        : order.totalAmount.toStringAsFixed(2);
    return '${order.currency == 'GHS' ? 'GH¢' : order.currency} $amount';
  }
}

class _OrderDetail extends StatelessWidget {
  const _OrderDetail({
    super.key,
    required this.icon,
    required this.text,
    required this.compact,
  });

  final IconData icon;
  final String text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 46 : 50),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 6 : 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFF0E2D0)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF78899A), size: compact ? 18 : 20),
          SizedBox(width: compact ? 8 : 9),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: const Color(0xFF78899A),
                fontSize: compact ? 11 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/*
// 4th Dec 2026 hide after team discussion
class _PerformanceCard extends StatelessWidget {
  const _PerformanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
      ),
      child: const Row(
        children: [
          Expanded(
            child: _PerformanceMetric(value: '94%', label: 'On-Time Delivery'),
          ),
          _PerformanceDivider(),
          Expanded(
            child: _PerformanceMetric(value: '8 min', label: 'Avg. Response'),
          ),
          _PerformanceDivider(),
          Expanded(
            child: _PerformanceMetric(value: '4.8', label: 'Customer Rating'),
          ),
        ],
      ),
    );
  }
}

class _PerformanceMetric extends StatelessWidget {
  const _PerformanceMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.accent,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF78899A),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _PerformanceDivider extends StatelessWidget {
  const _PerformanceDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 55, color: const Color(0xFFE7EEF3));
  }
}
*/
