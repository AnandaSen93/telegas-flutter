import 'package:flutter/foundation.dart';

import '../../../shared/models/job_status.dart';
import 'technician_home_api.dart';

class TechnicianHomeProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  TechnicianHomeData? _homepage;
  int _loadGeneration = 0;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  TechnicianHomeData? get homepage => _homepage;
  int get upcomingOrderCount =>
      (_homepage?.orders ?? const <TechnicianHomeOrder>[])
          .where((order) => order.status != JobStatus.completed)
          .length;

  TechnicianHomeOrder? get nextOrder {
    final orders = _homepage?.orders ?? const <TechnicianHomeOrder>[];
    for (final order in orders) {
      if (order.status == JobStatus.accepted ||
          order.status == JobStatus.onTheWay) {
        return order;
      }
    }
    for (final order in orders) {
      if (order.status == JobStatus.requested) return order;
    }
    return null;
  }

  Future<void> loadHomepage(
    TechnicianHomeApi api, {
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
    final generation = ++_loadGeneration;
    notifyListeners();
    try {
      _homepage = await api.getHomepage(accessToken: accessToken);
      if (generation == _loadGeneration) _hasLoaded = true;
    } on Exception catch (error) {
      if (generation == _loadGeneration) _error = error.toString();
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  bool advanceOrder(int orderId) {
    final homepage = _homepage;
    if (homepage == null) return false;

    final orderIndex = homepage.orders.indexWhere(
      (order) => order.id == orderId,
    );
    if (orderIndex == -1) return false;

    final order = homepage.orders[orderIndex];
    final nextStatus = switch (order.status) {
      JobStatus.requested => JobStatus.accepted,
      JobStatus.accepted => JobStatus.onTheWay,
      JobStatus.onTheWay => JobStatus.completed,
      JobStatus.completed => JobStatus.completed,
    };
    if (nextStatus == order.status) return false;

    final orders = [...homepage.orders];
    orders[orderIndex] = order.copyWith(status: nextStatus);
    _homepage = homepage.copyWith(orders: orders);
    notifyListeners();
    return true;
  }
}
