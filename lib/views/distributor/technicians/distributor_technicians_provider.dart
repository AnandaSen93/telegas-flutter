import 'package:flutter/foundation.dart';

import 'distributor_technicians_api.dart';

class DistributorTechniciansProvider extends ChangeNotifier {
  static const pageSize = 50;

  List<DistributorTechnician> _technicians = const [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  int _total = 0;
  int _page = 1;
  int _totalPages = 1;
  int _loadGeneration = 0;

  List<DistributorTechnician> get technicians =>
      List.unmodifiable(_technicians);
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  int get total => _total;
  int get page => _page;
  int get totalPages => _totalPages;
  bool get canLoadMore => _page < _totalPages;

  Future<void> loadPage(
    DistributorTechniciansApi api, {
    required String? accessToken,
    int page = 1,
    bool forceReload = false,
  }) async {
    if ((_isLoading && !forceReload) ||
        (!forceReload && _hasLoaded && page == _page)) {
      return;
    }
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
      final response = await api.getTechnicians(
        accessToken: accessToken,
        page: page,
        pageSize: pageSize,
      );
      if (generation != _loadGeneration) return;
      if (page == 1) {
        _technicians = response.items;
      } else {
        _technicians = [..._technicians, ...response.items];
      }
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
}
