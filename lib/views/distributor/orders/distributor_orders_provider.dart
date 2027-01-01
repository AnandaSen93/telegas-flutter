import 'package:flutter/foundation.dart';

import 'distributor_orders_api.dart';

class DistributorOrdersProvider extends ChangeNotifier {
  static const pageSize = 20;

  List<DistributorOrder> _pageItems = const [];
  String _searchQuery = '';
  String _jobsSearchQuery = '';
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  int _total = 0;
  int _page = 1;
  int _totalPages = 1;
  int _loadGeneration = 0;

  String get searchQuery => _searchQuery;
  String get jobsSearchQuery => _jobsSearchQuery;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  int get total => _total;
  int get page => _page;
  int get totalPages => _totalPages;
  bool get canGoToPreviousPage => _page > 1;
  bool get canGoToNextPage => _page < _totalPages;

  List<DistributorOrder> get orders {
    final query = _searchQuery.trim().toLowerCase();
    return _pageItems
        .where((order) => _matchesQuery(order, query))
        .toList(growable: false);
  }

  List<DistributorOrder> get completedJobs {
    final query = _jobsSearchQuery.trim().toLowerCase();
    return _pageItems
        .where((order) => order.isCompleted && _matchesQuery(order, query))
        .toList(growable: false);
  }

  Future<void> loadPage(
    DistributorOrdersApi api, {
    required String? accessToken,
    int page = 1,
    bool forceReload = false,
  }) async {
    if (_isLoading && !forceReload) return;
    if (!forceReload && _hasLoaded && page == _page) return;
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
      final response = await api.getOrders(
        accessToken: accessToken,
        page: page,
        pageSize: pageSize,
      );
      if (generation != _loadGeneration) return;
      _pageItems = response.items;
      _total = response.total;
      _page = response.page;
      _totalPages = response.totalPages;
      _hasLoaded = true;
    } on Exception catch (error) {
      if (generation == _loadGeneration) _error = error.toString();
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setJobsSearchQuery(String query) {
    if (_jobsSearchQuery == query) return;
    _jobsSearchQuery = query;
    notifyListeners();
  }

  static bool _matchesQuery(DistributorOrder order, String query) {
    return query.isEmpty ||
        order.orderNumber.toLowerCase().contains(query) ||
        order.customerName.toLowerCase().contains(query) ||
        order.summary.toLowerCase().contains(query) ||
        order.statusLabel.toLowerCase().contains(query);
  }
}
