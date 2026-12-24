import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/models/job_status.dart';
import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../orders/distributor_orders_api.dart';
import '../orders/distributor_orders_provider.dart';

class DistributorJobsView extends StatefulWidget {
  const DistributorJobsView({super.key});

  @override
  State<DistributorJobsView> createState() => _DistributorJobsViewState();
}

class _DistributorJobsViewState extends State<DistributorJobsView> {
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
      final provider = context.read<DistributorOrdersProvider>();
      unawaited(
        provider.loadPage(
          context.read<DistributorOrdersApi>(),
          accessToken: context.read<AuthSessionProvider>().accessToken,
          page: provider.page,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DistributorOrdersProvider>();
    final jobs = provider.completedJobs;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jobs',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFontFamily,
                    color: _ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Completed jobs.',
                  style: TextStyle(color: _muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: SizedBox(
              height: 52,
              child: TextField(
                key: const Key('distributor-jobs-search'),
                onChanged: provider.setJobsSearchQuery,
                style: const TextStyle(color: _ink, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search completed jobs...',
                  hintStyle: const TextStyle(color: _muted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: _muted, size: 23),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: !provider.hasLoaded && provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      key: Key('distributor-jobs-loading'),
                    ),
                  )
                : !provider.hasLoaded && provider.error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            provider.error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _muted, fontSize: 13),
                          ),
                          TextButton(
                            onPressed: () => unawaited(
                              provider.loadPage(
                                context.read<DistributorOrdersApi>(),
                                accessToken: context
                                    .read<AuthSessionProvider>()
                                    .accessToken,
                                page: provider.page,
                                forceReload: true,
                              ),
                            ),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  )
                : jobs.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No completed jobs match your search.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 13),
                      ),
                    ),
                  )
                : ListView.separated(
                    key: const Key('distributor-jobs-list'),
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                    itemCount: jobs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        _CompletedJobCard(job: jobs[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CompletedJobCard extends StatelessWidget {
  const _CompletedJobCard({required this.job});

  final DistributorOrder job;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('distributor-job-${job.orderNumber.toLowerCase()}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F8EE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.task_alt,
              color: Color(0xFF187343),
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.orderNumber,
                  style: const TextStyle(
                    color: _CompletedJobCard._ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  job.customerName,
                  style: const TextStyle(
                    color: _CompletedJobCard._muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  job.summary,
                  style: const TextStyle(
                    color: _CompletedJobCard._muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F8EE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              JobStatus.completed.label,
              style: const TextStyle(
                color: Color(0xFF187343),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
}
