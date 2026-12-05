import 'package:flutter/material.dart';

import '../../../shared/models/job_status.dart';

class DistributorOrder {
  const DistributorOrder({
    required this.id,
    required this.customerName,
    required this.summary,
    required this.status,
  });

  final String id;
  final String customerName;
  final String summary;
  final JobStatus status;

  String get statusLabel => status.label;

  Color get statusBackground => switch (status) {
    JobStatus.requested => const Color(0xFFFFE5DA),
    JobStatus.accepted => const Color(0xFFB5E0FF),
    JobStatus.onTheWay => const Color(0xFFEDF6FE),
    JobStatus.completed => const Color(0xFF56E883),
  };

  Color get statusForeground => switch (status) {
    JobStatus.requested => const Color(0xFFF86118),
    JobStatus.accepted => const Color(0xFF216B9B),
    JobStatus.onTheWay => const Color(0xFF71869A),
    JobStatus.completed => const Color(0xFF187343),
  };
}

class DistributorOrdersProvider extends ChangeNotifier {
  static const _orders = [
    DistributorOrder(
      id: 'TG-ORD-1048',
      customerName: 'Ama Mensah',
      summary: 'New refill request',
      status: JobStatus.requested,
    ),
    DistributorOrder(
      id: 'TG-ORD-1047',
      customerName: 'Kwame Boateng',
      summary: 'Request accepted',
      status: JobStatus.accepted,
    ),
    DistributorOrder(
      id: 'TG-ORD-1046',
      customerName: 'Akosua Frimpong',
      summary: 'Technician on the way',
      status: JobStatus.onTheWay,
    ),
    DistributorOrder(
      id: 'TG-ORD-1045',
      customerName: 'Kojo Antwi',
      summary: 'Job completed',
      status: JobStatus.completed,
    ),
  ];

  String _searchQuery = '';
  String _jobsSearchQuery = '';

  String get searchQuery => _searchQuery;
  String get jobsSearchQuery => _jobsSearchQuery;

  List<DistributorOrder> get orders {
    final query = _searchQuery.trim().toLowerCase();
    return _orders
        .where(
          (order) =>
              order.status != JobStatus.completed &&
              _matchesQuery(order, query),
        )
        .toList(growable: false);
  }

  List<DistributorOrder> get completedJobs {
    final query = _jobsSearchQuery.trim().toLowerCase();
    return _orders
        .where(
          (order) =>
              order.status == JobStatus.completed &&
              _matchesQuery(order, query),
        )
        .toList(growable: false);
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }

    _searchQuery = query;
    notifyListeners();
  }

  void setJobsSearchQuery(String query) {
    if (_jobsSearchQuery == query) {
      return;
    }

    _jobsSearchQuery = query;
    notifyListeners();
  }

  static bool _matchesQuery(DistributorOrder order, String query) {
    return query.isEmpty ||
        order.id.toLowerCase().contains(query) ||
        order.customerName.toLowerCase().contains(query) ||
        order.summary.toLowerCase().contains(query) ||
        order.statusLabel.toLowerCase().contains(query);
  }
}
