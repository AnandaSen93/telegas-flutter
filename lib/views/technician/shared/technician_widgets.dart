import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/models/job_status.dart';
import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../history/technician_history_api.dart';
import '../home/technician_home_api.dart';
import '../home/technician_home_provider.dart';
import '../jobs/technician_orders_api.dart';
import '../jobs/technician_jobs_provider.dart';
import '../notifications/technician_notifications_provider.dart';
import '../notifications/technician_notifications_view.dart';
import '../profile/technician_profile_provider.dart';

abstract final class TechnicianColors {
  static const background = Color(0xFFEEF5FA);
  static const ink = Color(0xFF1F3448);
  static const muted = Color(0xFF78899A);
  static const blue = Color(0xFF078FD0);
  static const darkBlue = Color(0xFF144E74);
  static const orange = Color(0xFFFF5A12);
  static const paleBlue = Color(0xFFEEF5FA);
}

class TechnicianPageHeader extends StatelessWidget {
  const TechnicianPageHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final unreadCount = context
        .watch<TechnicianNotificationsProvider>()
        .unreadCount;
    final profile = context.watch<TechnicianProfileProvider>();
    final userName = profile.name.isEmpty
        ? context.read<AuthSessionProvider>().user?.name
        : profile.name;
    final avatarUrl = profile.avatarUrl;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 18, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppTypography.headingFontFamily,
                    color: TechnicianColors.ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: TechnicianColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppProfileAvatar(
            name: userName,
            imageUrl: avatarUrl,
            radius: 22,
            backgroundColor: const Color(0xFFFFE9DF),
            foregroundColor: AppColors.accent,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 42,
            height: 45,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  key: const Key('technician-notifications'),
                  tooltip: 'Notifications',
                  padding: EdgeInsets.zero,
                  onPressed: () => showNotifications(context),
                  icon: const Icon(
                    Icons.notifications_none_outlined,
                    color: TechnicianColors.ink,
                    size: 31,
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: -1,
                    top: -2,
                    child: Container(
                      key: const Key('technician-notification-count'),
                      width: 19,
                      height: 19,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE84B43),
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
          ),
        ],
      ),
    );
  }

  static void showNotifications(BuildContext context) {
    final notifications = context.read<TechnicianNotificationsProvider>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: notifications,
          child: const TechnicianNotificationsView(),
        ),
      ),
    );
  }
}

class TechnicianSectionBanner extends StatelessWidget {
  const TechnicianSectionBanner({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 170),
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [TechnicianColors.darkBlue, Color(0xFF258FD5)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: AppTypography.headingFontFamily,
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class TechnicianSearchField extends StatelessWidget {
  const TechnicianSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: TextField(
        key: Key(
          'technician-search-${hint.toLowerCase().replaceAll(' ', '-')}',
        ),
        onChanged: onChanged,
        style: const TextStyle(color: TechnicianColors.ink, fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: TechnicianColors.muted,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: TechnicianColors.muted,
            size: 23,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class TechnicianJobCard extends StatelessWidget {
  const TechnicianJobCard({
    super.key,
    required this.job,
    this.showCompletionTime = false,
  });

  final TechnicianJob job;
  final bool showCompletionTime;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: Key('technician-job-${job.id.toLowerCase()}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => showTechnicianJobDetails(context, job),
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1EB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.work_outline,
                  color: TechnicianColors.orange,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.id,
                      style: const TextStyle(
                        fontFamily: AppTypography.headingFontFamily,
                        color: TechnicianColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      showCompletionTime
                          ? '${job.service}  •  ${job.timeLabel}'
                          : '${job.customerName}  •  ${job.service}',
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
              const SizedBox(width: 9),
              TechnicianStatusChip(status: job.status),
            ],
          ),
        ),
      ),
    );
  }
}

class TechnicianStatusChip extends StatelessWidget {
  const TechnicianStatusChip({super.key, required this.status});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      JobStatus.requested => (const Color(0xFFFFE9DF), TechnicianColors.orange),
      JobStatus.accepted => (const Color(0xFFBFE2FA), const Color(0xFF286D9B)),
      JobStatus.onTheWay => (const Color(0xFFEDF5FB), TechnicianColors.muted),
      JobStatus.completed => (const Color(0xFF5AF077), const Color(0xFF18703A)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: foreground, size: 8),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: foreground,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

void showTechnicianJobDetails(BuildContext context, TechnicianJob job) {
  final provider = context.read<TechnicianJobsProvider>();
  var isUpdating = false;
  String? updateError;
  showAppBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          decoration: const BoxDecoration(
            color: TechnicianColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  job.id,
                  style: const TextStyle(
                    color: TechnicianColors.ink,
                    fontFamily: AppTypography.headingFontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${job.customerName} · ${job.service}'
                  '${job.itemQuantity == null ? '' : ' × ${job.itemQuantity}'}',
                  style: const TextStyle(color: TechnicianColors.muted),
                ),
                const SizedBox(height: 18),
                _DetailLine(
                  icon: Icons.flag_outlined,
                  text: 'Status: ${job.status.label}',
                ),
                _DetailLine(
                  icon: Icons.location_on_outlined,
                  text: job.address.isEmpty
                      ? 'Address unavailable'
                      : job.address,
                ),
                if (job.distance.isNotEmpty || job.travelTime.isNotEmpty)
                  _DetailLine(
                    icon: Icons.route_outlined,
                    text: [
                      job.distance,
                      job.travelTime,
                    ].where((value) => value.isNotEmpty).join(' · '),
                  ),
                _DetailLine(
                  icon: Icons.schedule_outlined,
                  text: job.schedule.isEmpty
                      ? 'Schedule unavailable'
                      : job.schedule,
                ),
                _DetailLine(
                  icon: Icons.assignment_outlined,
                  text: job.instructions.isEmpty
                      ? 'No delivery instructions'
                      : job.instructions,
                ),
                if (job.orderType?.isNotEmpty == true)
                  _DetailLine(
                    icon: Icons.receipt_long_outlined,
                    text: 'Order type: ${job.orderType}',
                  ),
                if (job.customerPhone?.isNotEmpty == true)
                  _DetailLine(
                    icon: Icons.phone_outlined,
                    text: job.customerPhone!,
                  ),
                if (job.customerEmail?.isNotEmpty == true)
                  _DetailLine(
                    icon: Icons.email_outlined,
                    text: job.customerEmail!,
                  ),
                if (job.totalAmount != null)
                  _DetailLine(
                    icon: Icons.payments_outlined,
                    text:
                        'Total: ${job.currency ?? ''} '
                        '${job.totalAmount!.toStringAsFixed(2)}',
                  ),
                if (job.paymentStatus?.isNotEmpty == true)
                  _DetailLine(
                    icon: Icons.payment_outlined,
                    text: 'Payment status: ${job.paymentStatus}',
                  ),
                if (job.distributorName?.isNotEmpty == true)
                  _DetailLine(
                    icon: Icons.store_outlined,
                    text: 'Distributor: ${job.distributorName}',
                  ),
                const SizedBox(height: 16),
                if (updateError != null) ...[
                  Text(
                    updateError!,
                    key: const Key('technician-job-update-error'),
                    style: const TextStyle(
                      color: Color(0xFFB3261E),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (job.status == JobStatus.requested ||
                    job.status == JobStatus.accepted ||
                    job.status == JobStatus.onTheWay)
                  FilledButton(
                    key: const Key('technician-job-advance'),
                    onPressed: isUpdating
                        ? null
                        : () async {
                            setSheetState(() {
                              isUpdating = true;
                              updateError = null;
                            });
                            final nextStatus = job.status == JobStatus.onTheWay
                                ? JobStatus.completed
                                : JobStatus.onTheWay;
                            final accessToken = context
                                .read<AuthSessionProvider>()
                                .accessToken;
                            final ordersApi = context
                                .read<TechnicianOrdersApi>();
                            final historyApi = context
                                .read<TechnicianHistoryApi>();
                            final homeProvider = context
                                .read<TechnicianHomeProvider>();
                            final homeApi = context.read<TechnicianHomeApi>();
                            final messenger = ScaffoldMessenger.of(context);
                            try {
                              await provider.updateDeliveryStatus(
                                orderId: job.orderId,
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
                              if (!sheetContext.mounted) return;
                              Navigator.of(sheetContext).pop();
                              messenger
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${job.id} updated to '
                                      '${nextStatus.label}.',
                                    ),
                                  ),
                                );
                            } on Exception catch (error) {
                              if (sheetContext.mounted) {
                                setSheetState(() {
                                  isUpdating = false;
                                  updateError = error.toString();
                                });
                              }
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: TechnicianColors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isUpdating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(_nextActionLabel(job.status)),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: TechnicianColors.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: TechnicianColors.ink, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

String technicianNextActionLabel(JobStatus status) => switch (status) {
  JobStatus.requested => 'Start Work',
  JobStatus.onTheWay => 'End Work',
  JobStatus.accepted => 'Start Work',
  JobStatus.completed => '',
};

String _nextActionLabel(JobStatus status) => technicianNextActionLabel(status);
