import 'package:flutter/foundation.dart';

import 'estate_partner_home_api.dart';

class EstatePartnerHomeProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  EstateManagerHomepage? _homepage;
  int _loadGeneration = 0;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  EstateManagerHomepage? get homepage => _homepage;

  Future<void> loadHomepage(
    EstatePartnerHomeApi api, {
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

  String get dateLabel {
    final now = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final day = now.day;
    final suffix = switch (day % 100) {
      11 || 12 || 13 => 'th',
      _ => switch (day % 10) {
        1 => 'st',
        2 => 'nd',
        3 => 'rd',
        _ => 'th',
      },
    };
    return '${weekdays[now.weekday - 1]}, $day$suffix ${months[now.month - 1]}';
  }
}
