import 'package:flutter/foundation.dart';

import 'distributor_home_api.dart';

class DistributorHomeProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  DistributorHomeData? _homepage;
  int _loadGeneration = 0;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  DistributorHomeData? get homepage => _homepage;

  Future<void> loadHomepage(
    DistributorHomeApi api, {
    required String? accessToken,
    bool forceReload = false,
  }) async {
    if (_isLoading && !forceReload) return;
    if (!forceReload && _hasLoaded) return;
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
}
