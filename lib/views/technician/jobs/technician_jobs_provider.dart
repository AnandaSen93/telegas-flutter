import 'package:flutter/foundation.dart';

import '../../../shared/models/job_status.dart';
import '../../shared/api/api_exception.dart';
import '../history/technician_history_api.dart';
import 'technician_orders_api.dart';

class TechnicianJob {
  const TechnicianJob({
    required this.id,
    required this.orderId,
    required this.customerName,
    required this.service,
    required this.status,
    required this.address,
    required this.distance,
    required this.travelTime,
    required this.schedule,
    required this.instructions,
    required this.timeLabel,
    this.customerEmail,
    this.customerPhone,
    this.orderType,
    this.itemQuantity,
    this.paymentStatus,
    this.totalAmount,
    this.currency,
    this.distributorName,
  });

  final String id;
  final int orderId;
  final String customerName;
  final String service;
  final JobStatus status;
  final String address;
  final String distance;
  final String travelTime;
  final String schedule;
  final String instructions;
  final String timeLabel;
  final String? customerEmail;
  final String? customerPhone;
  final String? orderType;
  final int? itemQuantity;
  final String? paymentStatus;
  final num? totalAmount;
  final String? currency;
  final String? distributorName;

  TechnicianJob copyWith({JobStatus? status}) => TechnicianJob(
    id: id,
    orderId: orderId,
    customerName: customerName,
    service: service,
    status: status ?? this.status,
    address: address,
    distance: distance,
    travelTime: travelTime,
    schedule: schedule,
    instructions: instructions,
    timeLabel: timeLabel,
    customerEmail: customerEmail,
    customerPhone: customerPhone,
    orderType: orderType,
    itemQuantity: itemQuantity,
    paymentStatus: paymentStatus,
    totalAmount: totalAmount,
    currency: currency,
    distributorName: distributorName,
  );
}

class TechnicianJobsProvider extends ChangeNotifier {
  final List<TechnicianJob> _jobs = [];
  final List<TechnicianJob> _historyJobs = [];
  TechnicianOrdersPage? _ordersPage;
  TechnicianOrdersPage? _historyPage;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  bool _isHistoryLoading = false;
  bool _hasLoadedHistory = false;
  String? _historyError;
  int _ordersLoadGeneration = 0;
  int _historyLoadGeneration = 0;

  List<TechnicianJob> get jobs => List.unmodifiable(_jobs);
  List<TechnicianJob> get historyJobs => List.unmodifiable(_historyJobs);
  TechnicianOrdersPage? get ordersPage => _ordersPage;
  TechnicianOrdersPage? get historyPage => _historyPage;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  bool get isHistoryLoading => _isHistoryLoading;
  bool get hasLoadedHistory => _hasLoadedHistory;
  String? get historyError => _historyError;

  Future<void> loadOrders(
    TechnicianOrdersApi api, {
    required String? accessToken,
    bool forceReload = false,
  }) async {
    if (_isLoading || (!forceReload && _hasLoaded)) return;
    if (accessToken == null || accessToken.trim().isEmpty) {
      _error = 'Your login session has expired. Please sign in again.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    final generation = ++_ordersLoadGeneration;
    notifyListeners();
    try {
      final page = await api.getOrders(accessToken: accessToken);
      if (generation == _ordersLoadGeneration) {
        _ordersPage = page;
        _jobs
          ..clear()
          ..addAll(page.items.map(_toJob));
        _hasLoaded = true;
      }
    } on Exception catch (error) {
      if (generation == _ordersLoadGeneration) _error = error.toString();
    } finally {
      if (generation == _ordersLoadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadHistory(
    TechnicianHistoryApi api, {
    required String? accessToken,
    bool forceReload = false,
  }) async {
    if (_isHistoryLoading || (!forceReload && _hasLoadedHistory)) return;
    if (accessToken == null || accessToken.trim().isEmpty) {
      _historyError = 'Your login session has expired. Please sign in again.';
      notifyListeners();
      return;
    }

    _isHistoryLoading = true;
    _historyError = null;
    final generation = ++_historyLoadGeneration;
    notifyListeners();
    try {
      final page = await api.getHistory(accessToken: accessToken);
      if (generation == _historyLoadGeneration) {
        _historyPage = page;
        _historyJobs
          ..clear()
          ..addAll(page.items.map(_toJob));
        _hasLoadedHistory = true;
      }
    } on Exception catch (error) {
      if (generation == _historyLoadGeneration) {
        _historyError = error.toString();
      }
    } finally {
      if (generation == _historyLoadGeneration) {
        _isHistoryLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> updateDeliveryStatus({
    required int orderId,
    required JobStatus status,
    required TechnicianOrdersApi ordersApi,
    required TechnicianHistoryApi historyApi,
    required String? accessToken,
  }) async {
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Your login session has expired. Please sign in again.',
      );
    }
    await ordersApi.updateDeliveryStatus(
      orderId: orderId,
      status: status,
      accessToken: accessToken,
    );
    await loadOrders(ordersApi, accessToken: accessToken, forceReload: true);
    if (status == JobStatus.completed) {
      await loadHistory(
        historyApi,
        accessToken: accessToken,
        forceReload: true,
      );
    }
  }

  TechnicianJob _toJob(TechnicianOrder order) {
    final deliveryNote = order.deliveryNote?.trim() ?? '';
    final customerNotes = order.customerNotes?.trim() ?? '';
    final deliveryDate = _formatOrderDate(order.deliveryDate);
    final deliveryTimeSlot = order.deliveryTimeSlot ?? '';
    return TechnicianJob(
      id: order.orderNumber,
      orderId: order.id,
      customerName: order.customerName,
      service: order.itemSummary.itemName,
      status: order.jobStatus,
      address: order.shippingAddress?.formattedAddress ?? '',
      distance: '',
      travelTime: '',
      schedule: [
        deliveryDate,
        deliveryTimeSlot,
      ].where((value) => value.isNotEmpty).join(' · '),
      instructions: deliveryNote.isNotEmpty
          ? deliveryNote
          : customerNotes.isNotEmpty
          ? customerNotes
          : '',
      timeLabel: _formatOrderDate(
        order.completedAt ?? order.deliveryDate ?? order.createdAt,
      ),
      customerEmail: order.customerEmail,
      customerPhone: order.customerPhone,
      orderType: order.orderType,
      itemQuantity: order.itemSummary.quantity,
      paymentStatus: order.paymentStatus,
      totalAmount: order.totalAmount,
      currency: order.currency,
      distributorName: order.distributorName,
    );
  }

  List<TechnicianJob> get activeJobs => _jobs
      .where(
        (job) =>
            job.status == JobStatus.accepted ||
            job.status == JobStatus.onTheWay,
      )
      .toList();
  List<TechnicianJob> get assignedJobs =>
      _jobs.where((job) => job.status != JobStatus.completed).toList();
  List<TechnicianJob> get completedJobs => List.unmodifiable(_historyJobs);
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
  int get completedCount =>
      _jobs.where((job) => job.status == JobStatus.completed).length;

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

String _formatOrderDate(String? value) {
  if (value == null || value.isEmpty) return '';
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  final month = const [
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
  ][date.month - 1];
  return '${date.day} $month ${date.year}';
}
