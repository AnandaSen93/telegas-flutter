import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../../shared/models/job_status.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../history/technician_history_api.dart';
import '../jobs/technician_jobs_provider.dart';
import '../jobs/technician_orders_api.dart';
import '../shared/technician_widgets.dart';
import 'technician_home_api.dart';
import 'technician_home_provider.dart';

class TechnicianHomeView extends StatefulWidget {
  const TechnicianHomeView({super.key});

  @override
  State<TechnicianHomeView> createState() => _TechnicianHomeViewState();
}

class _TechnicianHomeViewState extends State<TechnicianHomeView> {
  var _loadStarted = false;
  var _isUpdatingOrder = false;
  final PageController _nextJobController = PageController();

  @override
  void dispose() {
    _nextJobController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authSession = context.read<AuthSessionProvider>();
      unawaited(
        context.read<TechnicianHomeProvider>().loadHomepage(
          context.read<TechnicianHomeApi>(),
          accessToken: authSession.accessToken,
          forceReload: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TechnicianHomeProvider>();
    final homepage = provider.homepage;
    final upcomingOrders = provider.upcomingOrders;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const TechnicianPageHeader(
            title: 'Technician Dashboard',
            subtitle: 'Manage your assigned jobs and service tasks.',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: Divider(height: 1, color: Color(0xFFBAC7D1)),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: const Key('technician-dashboard-scroll'),
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (homepage == null && provider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(
                          key: Key('technician-home-loading'),
                        ),
                      ),
                    )
                  else if (homepage == null && provider.error != null)
                    _HomepageError(
                      message: provider.error!,
                      onRetry: () => _reloadHomepage(context),
                    )
                  else if (homepage != null) ...[
                    _WelcomeSummary(
                      assignedCount: homepage.assignedPendingOrderCount,
                      acceptedCount: homepage.acceptedOrderCount,
                      completedCount: homepage.completedOrderCount,
                    ),
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Next job',
                            style: TextStyle(
                              fontFamily: AppTypography.headingFontFamily,
                              color: TechnicianColors.ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        if (upcomingOrders.isNotEmpty)
                          Text(
                           '01/${provider.upcomingOrderCount.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              color: TechnicianColors.ink,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (upcomingOrders.isEmpty)
                      const _NoUpcomingJobs()
                    else
                      SizedBox(
                        height: 390,
                        child: PageView.builder(
                          controller: _nextJobController,
                          itemCount: upcomingOrders.length,
                          itemBuilder: (context, index) {
                            final order = upcomingOrders[index];
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index == upcomingOrders.length - 1
                                    ? 0
                                    : 12,
                              ),
                              child: _NextJobCard(
                                order: order,
                                isUpdating: _isUpdatingOrder,
                                onAdvance: () => _advanceOrder(context, order),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _reloadHomepage(BuildContext context) {
    final authSession = context.read<AuthSessionProvider>();
    unawaited(
      context.read<TechnicianHomeProvider>().loadHomepage(
        context.read<TechnicianHomeApi>(),
        accessToken: authSession.accessToken,
        forceReload: true,
      ),
    );
  }

  Future<void> _advanceOrder(
    BuildContext context,
    TechnicianHomeOrder order,
  ) async {
    setState(() => _isUpdatingOrder = true);
    final accessToken = context.read<AuthSessionProvider>().accessToken;
    final jobsProvider = context.read<TechnicianJobsProvider>();
    final ordersApi = context.read<TechnicianOrdersApi>();
    final historyApi = context.read<TechnicianHistoryApi>();
    final homeProvider = context.read<TechnicianHomeProvider>();
    final homeApi = context.read<TechnicianHomeApi>();
    final messenger = ScaffoldMessenger.of(context);
    if (order.status != JobStatus.requested &&
        order.status != JobStatus.accepted &&
        order.status != JobStatus.onTheWay) {
      setState(() => _isUpdatingOrder = false);
      return;
    }
    final nextStatus = order.status == JobStatus.onTheWay
        ? JobStatus.completed
        : JobStatus.onTheWay;
    try {
      await jobsProvider.updateDeliveryStatus(
        orderId: order.id,
        status: nextStatus,
        ordersApi: ordersApi,
        historyApi: historyApi,
        accessToken: accessToken,
      );
      await homeProvider.loadHomepage(
        homeApi,
        accessToken: accessToken,
        forceReload: true,
      );
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${order.orderNumber} updated to ${nextStatus.label}.',
            ),
          ),
        );
    } on Exception catch (error) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isUpdatingOrder = false);
    }
  }
}

class _WelcomeSummary extends StatelessWidget {
  const _WelcomeSummary({
    required this.assignedCount,
    required this.acceptedCount,
    required this.completedCount,
  });

  final int assignedCount;
  final int acceptedCount;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [TechnicianColors.darkBlue, Color(0xFF258FD5)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${_weekday(date.weekday).toUpperCase()}, '
            '${months[date.month - 1].toUpperCase()} ${date.day}',
            style: const TextStyle(
              color: Color(0xFFAAC7DD),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ready for the road,\nDaniel?',
            style: TextStyle(
              color: Colors.white,
              fontFamily: AppTypography.headingFontFamily,
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0x558FC2E3), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              _SummaryMetric(
                count: assignedCount,
                label: 'Assigned',
                key: const Key('technician-assigned-count'),
              ),
              const SizedBox(width: 10),
              _SummaryMetric(
                count: acceptedCount,
                label: 'On the Way',
                key: const Key('technician-accepted-count'),
              ),
              const SizedBox(width: 10),
              _SummaryMetric(
                count: completedCount,
                label: 'Completed',
                key: const Key('technician-completed-count'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _weekday(int weekday) => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ][weekday - 1];
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({super.key, required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 78,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              count.toString().padLeft(2, '0'),
              style: const TextStyle(
                fontFamily: AppTypography.headingFontFamily,
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextJobCard extends StatelessWidget {
  const _NextJobCard({
    required this.order,
    required this.onAdvance,
    required this.isUpdating,
  });

  final TechnicianHomeOrder order;
  final VoidCallback onAdvance;
  final bool isUpdating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: TechnicianColors.background,
                child: Text(
                  _initials(order.customerName),
                  style: const TextStyle(
                    color: TechnicianColors.ink,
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
                      order.customerName,
                      style: const TextStyle(
                        color: TechnicianColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${order.orderNumber}  •  ${order.itemName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: TechnicianColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('technician-call-customer'),
                tooltip: 'Call customer',
                onPressed: () => ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text('Customer calling is not connected yet.'),
                    ),
                  ),
                icon: const Icon(
                  Icons.phone_outlined,
                  color: TechnicianColors.blue,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: TechnicianColors.background,
                  fixedSize: const Size(50, 50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _JobInfoRow(
            icon: Icons.map_outlined,
            primary: order.address.isEmpty
                ? 'Address unavailable'
                : order.address,
            secondary: '—  •  —',
          ),
          const SizedBox(height: 10),
          _JobInfoRow(
            icon: Icons.access_time,
            primary: _deliveryDateLabel(order.deliveryDate),
            secondary: order.deliveryTimeSlot.isEmpty
                ? 'Time not set'
                : order.deliveryTimeSlot,
          ),
          const SizedBox(height: 10),
          _JobInfoRow(
            icon: Icons.assignment_outlined,
            primary: 'Delivery instructions',
            secondary: order.instructions,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              key: const Key('technician-dashboard-action'),
              onPressed:
                  (order.status != JobStatus.requested &&
                          order.status != JobStatus.accepted &&
                          order.status != JobStatus.onTheWay) ||
                      isUpdating
                  ? null
                  : onAdvance,
              style: FilledButton.styleFrom(
                backgroundColor: TechnicianColors.orange,
                foregroundColor: Colors.white,
                disabledBackgroundColor: TechnicianColors.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isUpdating)
                    const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  else ...[
                    Text(
                      technicianNextActionLabel(order.status),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 19),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) => name
      .split(' ')
      .take(2)
      .map((part) => part.isNotEmpty ? part[0] : '')
      .join()
      .toUpperCase();
}

class _HomepageError extends StatelessWidget {
  const _HomepageError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: TechnicianColors.muted, fontSize: 14),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const Key('technician-home-retry'),
          onPressed: onRetry,
          child: const Text('Retry'),
        ),
      ],
    );
  }
}

String _deliveryDateLabel(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return value.isEmpty ? 'Date not set' : value;

  final now = DateTime.now();
  if (date.year == now.year && date.month == now.month && date.day == now.day) {
    return 'Today';
  }
  return '${date.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][date.month - 1]}';
}

class _JobInfoRow extends StatelessWidget {
  const _JobInfoRow({
    required this.icon,
    required this.primary,
    required this.secondary,
  });

  final IconData icon;
  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: TechnicianColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white,
            child: Icon(icon, color: TechnicianColors.blue, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  primary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: TechnicianColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  secondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: TechnicianColors.muted,
                    fontSize: 12,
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

class _NoUpcomingJobs extends StatelessWidget {
  const _NoUpcomingJobs();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 40,
            color: TechnicianColors.blue,
          ),
          SizedBox(height: 10),
          Text(
            'You’re all caught up',
            style: TextStyle(
              color: TechnicianColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'New assigned jobs will appear here.',
            style: TextStyle(color: TechnicianColors.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
