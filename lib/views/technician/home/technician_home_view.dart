import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../../shared/models/job_status.dart';
import '../jobs/technician_jobs_provider.dart';
import '../shared/technician_widgets.dart';

import '../../../shared/theme/app_design.dart';

class TechnicianHomeView extends StatelessWidget {
  const TechnicianHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TechnicianJobsProvider>();
    final nextJob = provider.nextJob;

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
                  _WelcomeSummary(
                    assignedCount: provider.assignedCount,
                    acceptedCount: provider.acceptedCount,
                    completedCount: provider.completedCount,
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
                      if (nextJob != null)
                        Text(
                          '01/${provider.upcomingJobs.length.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: TechnicianColors.ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (nextJob == null)
                    const _NoUpcomingJobs()
                  else
                    _NextJobCard(job: nextJob),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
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
                label: 'Accepted',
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
                fontFamily: AppTypography.headingFontFamily,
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
  const _NextJobCard({required this.job});

  final TechnicianJob job;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TechnicianJobsProvider>();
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
                  _initials(job.customerName),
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
                      job.customerName,
                      style: const TextStyle(
                        color: TechnicianColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${job.id}  •  ${job.service}'
                      '${job.service == 'Refill delivery' ? ' 14.5 kg' : ''}',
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
            primary: job.address,
            secondary: '${job.distance}  •  ${job.travelTime}',
          ),
          const SizedBox(height: 10),
          _JobInfoRow(
            icon: Icons.access_time,
            primary: 'Today',
            secondary: job.schedule.split('·').last.trim(),
          ),
          const SizedBox(height: 10),
          _JobInfoRow(
            icon: Icons.assignment_outlined,
            primary: 'Delivery instructions',
            secondary: job.instructions,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              key: const Key('technician-dashboard-action'),
              onPressed: job.status == JobStatus.completed
                  ? null
                  : () {
                      provider.advanceJob(job.id);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              '${job.id} updated to '
                              '${_nextStatus(job.status).label}.',
                            ),
                          ),
                        );
                    },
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
                  Text(
                    technicianNextActionLabel(job.status),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, size: 19),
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

  JobStatus _nextStatus(JobStatus status) => switch (status) {
    JobStatus.requested => JobStatus.accepted,
    JobStatus.accepted => JobStatus.onTheWay,
    JobStatus.onTheWay => JobStatus.completed,
    JobStatus.completed => JobStatus.completed,
  };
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
