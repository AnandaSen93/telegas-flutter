import 'package:flutter/foundation.dart';

import '../../../shared/models/job_status.dart';

class TechnicianJob {
  const TechnicianJob({
    required this.id,
    required this.customerName,
    required this.service,
    required this.status,
    required this.address,
    required this.distance,
    required this.travelTime,
    required this.schedule,
    required this.instructions,
    required this.timeLabel,
  });

  final String id;
  final String customerName;
  final String service;
  final JobStatus status;
  final String address;
  final String distance;
  final String travelTime;
  final String schedule;
  final String instructions;
  final String timeLabel;

  TechnicianJob copyWith({JobStatus? status}) => TechnicianJob(
    id: id,
    customerName: customerName,
    service: service,
    status: status ?? this.status,
    address: address,
    distance: distance,
    travelTime: travelTime,
    schedule: schedule,
    instructions: instructions,
    timeLabel: timeLabel,
  );
}

class TechnicianJobsProvider extends ChangeNotifier {
  final List<TechnicianJob> _jobs = [
    const TechnicianJob(
      id: 'TG-JOB-1001',
      customerName: 'Ama Mensah',
      service: 'Refill delivery',
      status: JobStatus.requested,
      address: 'Unit B14, Cantonments Gardens',
      distance: '4.2 km',
      travelTime: '12 min drive',
      schedule: 'Today · 10:00 AM to 03:00 PM',
      instructions: 'Call on arrival',
      timeLabel: 'Assigned today',
    ),
    const TechnicianJob(
      id: 'TG-JOB-1002',
      customerName: 'Kwame Boateng',
      service: 'Meter inspection',
      status: JobStatus.accepted,
      address: 'East Legon, Accra',
      distance: '7.8 km',
      travelTime: '20 min drive',
      schedule: 'Today · 02:00 PM to 05:00 PM',
      instructions: 'Ask for the building manager',
      timeLabel: 'Assigned today',
    ),
    const TechnicianJob(
      id: 'TG-JOB-1003',
      customerName: 'Akosua Frimpong',
      service: 'Installation',
      status: JobStatus.onTheWay,
      address: 'Airport Residential Area',
      distance: '5.1 km',
      travelTime: '15 min drive',
      schedule: 'Today · 03:00 PM to 06:00 PM',
      instructions: 'Call on arrival',
      timeLabel: 'Assigned today',
    ),
    const TechnicianJob(
      id: 'TG-JOB-0998',
      customerName: 'Kojo Antwi',
      service: 'Refill delivery',
      status: JobStatus.completed,
      address: 'Cantonments, Accra',
      distance: '3.2 km',
      travelTime: '10 min drive',
      schedule: 'Yesterday',
      instructions: 'Delivery completed',
      timeLabel: 'Completed yesterday',
    ),
    const TechnicianJob(
      id: 'TG-JOB-0996',
      customerName: 'Esi Owusu',
      service: 'Meter replacement',
      status: JobStatus.completed,
      address: 'Osu, Accra',
      distance: '6.4 km',
      travelTime: '18 min drive',
      schedule: 'Nov 29',
      instructions: 'Service completed',
      timeLabel: 'Completed Nov 29',
    ),
    const TechnicianJob(
      id: 'TG-JOB-0992',
      customerName: 'Noah Mensah',
      service: 'Safety inspection',
      status: JobStatus.completed,
      address: 'Labone, Accra',
      distance: '2.7 km',
      travelTime: '8 min drive',
      schedule: 'Nov 27',
      instructions: 'Inspection completed',
      timeLabel: 'Completed Nov 27',
    ),
  ];

  List<TechnicianJob> get jobs => List.unmodifiable(_jobs);
  List<TechnicianJob> get activeJobs => _jobs
      .where(
        (job) =>
            job.status == JobStatus.accepted ||
            job.status == JobStatus.onTheWay,
      )
      .toList();
  List<TechnicianJob> get assignedJobs =>
      _jobs.where((job) => job.status != JobStatus.completed).toList();
  List<TechnicianJob> get completedJobs =>
      _jobs.where((job) => job.status == JobStatus.completed).toList();
  List<TechnicianJob> get upcomingJobs => _jobs
      .where(
        (job) =>
            job.status == JobStatus.requested ||
            job.status == JobStatus.accepted,
      )
      .toList();
  int get assignedCount => assignedJobs.length;
  int get acceptedCount =>
      _jobs.where((job) => job.status == JobStatus.accepted).length;
  int get completedCount => completedJobs.length;

  TechnicianJob? get nextJob {
    for (final job in _jobs) {
      if (job.status == JobStatus.accepted ||
          job.status == JobStatus.onTheWay) {
        return job;
      }
    }
    for (final job in _jobs) {
      if (job.status == JobStatus.requested) {
        return job;
      }
    }
    return null;
  }

  List<TechnicianJob> searchJobs(Iterable<TechnicianJob> jobs, String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return jobs.toList();
    }
    return jobs
        .where(
          (job) =>
              job.id.toLowerCase().contains(normalizedQuery) ||
              job.customerName.toLowerCase().contains(normalizedQuery) ||
              job.service.toLowerCase().contains(normalizedQuery),
        )
        .toList();
  }

  bool advanceJob(String id) {
    final index = _jobs.indexWhere((job) => job.id == id);
    if (index == -1 || _jobs[index].status == JobStatus.completed) {
      return false;
    }

    final nextStatus = switch (_jobs[index].status) {
      JobStatus.requested => JobStatus.accepted,
      JobStatus.accepted => JobStatus.onTheWay,
      JobStatus.onTheWay => JobStatus.completed,
      JobStatus.completed => JobStatus.completed,
    };
    if (nextStatus == _jobs[index].status) {
      return false;
    }

    _jobs[index] = _jobs[index].copyWith(status: nextStatus);
    notifyListeners();
    return true;
  }
}
