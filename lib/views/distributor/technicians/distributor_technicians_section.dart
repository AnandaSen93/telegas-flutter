import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import 'distributor_technicians_api.dart';
import 'distributor_technicians_provider.dart';

class DistributorTechniciansSection extends StatefulWidget {
  const DistributorTechniciansSection({super.key});

  @override
  State<DistributorTechniciansSection> createState() =>
      _DistributorTechniciansSectionState();
}

class _DistributorTechniciansSectionState
    extends State<DistributorTechniciansSection> {
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadPage(1, forceReload: true);
    });
  }

  void _loadPage(int page, {bool forceReload = false}) {
    unawaited(
      context.read<DistributorTechniciansProvider>().loadPage(
        context.read<DistributorTechniciansApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
        page: page,
        forceReload: forceReload,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DistributorTechniciansProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Technicians',
                style: TextStyle(
                  fontFamily: AppTypography.headingFontFamily,
                  color: _ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (provider.hasLoaded)
              Text(
                '${provider.total}',
                key: const Key('distributor-technician-count'),
                style: const TextStyle(
                  color: _muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (!provider.hasLoaded && provider.isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(
                key: Key('distributor-technicians-loading'),
              ),
            ),
          )
        else if (!provider.hasLoaded && provider.error != null)
          _TechniciansMessage(
            message: provider.error!,
            actionLabel: 'Try again',
            onRetry: () => _loadPage(1, forceReload: true),
          )
        else if (provider.technicians.isEmpty)
          Container(
            key: const Key('distributor-technicians-empty'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'No technicians found.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 13),
            ),
          )
        else ...[
          for (final technician in provider.technicians)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TechnicianCard(technician: technician),
            ),
          if (provider.error != null)
            _TechniciansMessage(
              message: provider.error!,
              actionLabel: 'Retry',
              onRetry: () => _loadPage(provider.page + 1),
            )
          else if (provider.canLoadMore)
            Center(
              child: TextButton(
                key: const Key('distributor-technicians-load-more'),
                onPressed: provider.isLoading
                    ? null
                    : () => _loadPage(provider.page + 1),
                child: provider.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Load more technicians'),
              ),
            ),
        ],
      ],
    );
  }
}

class _TechnicianCard extends StatelessWidget {
  const _TechnicianCard({required this.technician});

  final DistributorTechnician technician;

  @override
  Widget build(BuildContext context) {
    final details = [
      technician.employeeCode,
      technician.vehicleType == null
          ? null
          : _humanize(technician.vehicleType!),
      technician.vehicleRegistrationNumber,
    ].where((value) => value != null && value.isNotEmpty).join(' · ');
    final contact = [
      technician.phone,
      technician.email,
    ].where((value) => value != null && value.isNotEmpty).join(' · ');

    return Container(
      key: Key('distributor-technician-${technician.id}'),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFFFF2EC),
                child: Text(
                  _initials(technician.name),
                  style: const TextStyle(
                    color: AppColors.accent,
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
                      technician.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1F3448),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        details,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF78899A),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (technician.availabilityStatus != null)
                _StatusBadge(
                  text: _humanize(technician.availabilityStatus!),
                  available:
                      technician.availabilityStatus!.toUpperCase() ==
                      'AVAILABLE',
                ),
            ],
          ),
          if (contact.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              contact,
              style: const TextStyle(
                color: _TechnicianCard._muted,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TechnicianMetric(
                  label: 'Workload',
                  value: technician.currentWorkload,
                ),
              ),
              Expanded(
                child: _TechnicianMetric(
                  label: 'Active',
                  value: technician.activeJobs,
                ),
              ),
              Expanded(
                child: _TechnicianMetric(
                  label: 'Completed',
                  value: technician.completedJobs,
                ),
              ),
              Expanded(
                child: _TechnicianMetric(
                  label: 'Overdue',
                  value: technician.overdueJobs,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static const _muted = Color(0xFF78899A);

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  static String _humanize(String value) => value
      .toLowerCase()
      .split('_')
      .map(
        (part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}',
      )
      .join(' ');
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.text, required this.available});

  final String text;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final color = available ? const Color(0xFF187343) : const Color(0xFF78899A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: available ? const Color(0xFFE7F8EE) : const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TechnicianMetric extends StatelessWidget {
  const _TechnicianMetric({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: Color(0xFF1F3448),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF78899A), fontSize: 9),
        ),
      ],
    );
  }
}

class _TechniciansMessage extends StatelessWidget {
  const _TechniciansMessage({
    required this.message,
    required this.actionLabel,
    required this.onRetry,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF78899A), fontSize: 12),
          ),
          TextButton(onPressed: onRetry, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
