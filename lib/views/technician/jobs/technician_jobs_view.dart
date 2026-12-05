import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'technician_jobs_provider.dart';
import '../shared/technician_widgets.dart';

class TechnicianJobsView extends StatefulWidget {
  const TechnicianJobsView({super.key});

  @override
  State<TechnicianJobsView> createState() => _TechnicianJobsViewState();
}

class _TechnicianJobsViewState extends State<TechnicianJobsView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TechnicianJobsProvider>();
    final jobs = provider.searchJobs(provider.activeJobs, _query);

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
                if (jobs.isEmpty)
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
