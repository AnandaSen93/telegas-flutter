import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/auth/auth_session_provider.dart';
import '../shared/technician_widgets.dart';
import 'technician_jobs_provider.dart';
import 'technician_orders_api.dart';

class TechnicianJobsView extends StatefulWidget {
  const TechnicianJobsView({super.key});

  @override
  State<TechnicianJobsView> createState() => _TechnicianJobsViewState();
}

class _TechnicianJobsViewState extends State<TechnicianJobsView> {
  var _loadStarted = false;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authSession = context.read<AuthSessionProvider>();
      unawaited(
        context.read<TechnicianJobsProvider>().loadOrders(
          context.read<TechnicianOrdersApi>(),
          accessToken: authSession.accessToken,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TechnicianJobsProvider>();
    final jobs = provider.searchJobs(provider.assignedJobs, _query);

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const TechnicianPageHeader(title: 'Work & Assignments'),
          Expanded(
            child: ListView(
              key: const Key('technician-my-jobs-scroll'),
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
              children: [
                const TechnicianSectionBanner(
                  title: 'My Jobs',
                  description: 'View and manage your assigned service tasks.',
                ),
                const SizedBox(height: 22),
                TechnicianSearchField(
                  hint: 'Search my jobs...',
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 20),
                if (!provider.hasLoaded && provider.error == null)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(
                        key: Key('technician-jobs-loading'),
                      ),
                    ),
                  )
                else if (!provider.hasLoaded && provider.error != null)
                  _JobsError(
                    message: provider.error!,
                    onRetry: () => _reloadOrders(context),
                  )
                else if (jobs.isEmpty)
                  const _NoJobs(message: 'No jobs match your search.')
                else
                  for (final job in jobs) ...[
                    TechnicianJobCard(job: job),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _reloadOrders(BuildContext context) {
    final authSession = context.read<AuthSessionProvider>();
    unawaited(
      context.read<TechnicianJobsProvider>().loadOrders(
        context.read<TechnicianOrdersApi>(),
        accessToken: authSession.accessToken,
        forceReload: true,
      ),
    );
  }
}

class _JobsError extends StatelessWidget {
  const _JobsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: TechnicianColors.muted, fontSize: 13),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        key: const Key('technician-jobs-retry'),
        onPressed: onRetry,
        child: const Text('Retry'),
      ),
    ],
  );
}

class _NoJobs extends StatelessWidget {
  const _NoJobs({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: TechnicianColors.muted, fontSize: 13),
      ),
    );
  }
}
