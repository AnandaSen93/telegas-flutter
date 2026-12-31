import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/auth/auth_session_provider.dart';
import 'technician_history_api.dart';
import '../jobs/technician_jobs_provider.dart';
import '../shared/technician_widgets.dart';

class TechnicianHistoryView extends StatefulWidget {
  const TechnicianHistoryView({super.key});

  @override
  State<TechnicianHistoryView> createState() => _TechnicianHistoryViewState();
}

class _TechnicianHistoryViewState extends State<TechnicianHistoryView> {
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
        context.read<TechnicianJobsProvider>().loadHistory(
          context.read<TechnicianHistoryApi>(),
          accessToken: authSession.accessToken,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TechnicianJobsProvider>();
    final jobs = provider.searchJobs(provider.completedJobs, _query);

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const TechnicianPageHeader(title: 'Job History'),
          Expanded(
            child: ListView(
              key: const Key('technician-history-scroll'),
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
              children: [
                const TechnicianSectionBanner(
                  title: 'Completed Jobs',
                  description:
                      'Track your past assignments and service records.',
                ),
                const SizedBox(height: 22),
                TechnicianSearchField(
                  hint: 'Search history...',
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 20),
                if (!provider.hasLoadedHistory && provider.historyError == null)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(
                        key: Key('technician-history-loading'),
                      ),
                    ),
                  )
                else if (!provider.hasLoadedHistory &&
                    provider.historyError != null)
                  _HistoryError(
                    message: provider.historyError!,
                    onRetry: () => _reloadHistory(context),
                  )
                else if (jobs.isEmpty)
                  const _NoHistory()
                else
                  for (final job in jobs) ...[
                    TechnicianJobCard(job: job, showCompletionTime: true),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _reloadHistory(BuildContext context) {
    final authSession = context.read<AuthSessionProvider>();
    unawaited(
      context.read<TechnicianJobsProvider>().loadHistory(
        context.read<TechnicianHistoryApi>(),
        accessToken: authSession.accessToken,
        forceReload: true,
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.message, required this.onRetry});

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
        key: const Key('technician-history-retry'),
        onPressed: onRetry,
        child: const Text('Retry'),
      ),
    ],
  );
}

class _NoHistory extends StatelessWidget {
  const _NoHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'No completed jobs match your search.',
        textAlign: TextAlign.center,
        style: TextStyle(color: TechnicianColors.muted, fontSize: 13),
      ),
    );
  }
}
