import 'package:flutter/foundation.dart';

class CustomerHomeProvider extends ChangeNotifier {
  static const refillThreshold = 30.0;

  bool _hasPurchasedProducts = false;
  String _selectedPackageFilter = 'All';
  double _remainingPercentage = 70;

  bool get hasPurchasedProducts => _hasPurchasedProducts;
  String get selectedPackageFilter => _selectedPackageFilter;
  double get remainingPercentage => _remainingPercentage;

  void setHasPurchasedProducts(bool hasProducts) {
    if (_hasPurchasedProducts == hasProducts) {
      return;
    }

    _hasPurchasedProducts = hasProducts;
    notifyListeners();
  }

  void setRemainingPercentage(double percentage) {
    if (!percentage.isFinite || percentage < 0 || percentage > 100) {
      throw ArgumentError.value(
        percentage,
        'percentage',
        'Must be a finite value between 0 and 100.',
      );
    }
    if (_remainingPercentage == percentage) {
      return;
    }

    _remainingPercentage = percentage;
    notifyListeners();
  }

  void setPackageFilter(String filter) {
    if (!const ['All', 'Gas', 'Water', 'Water + Gas'].contains(filter) ||
        _selectedPackageFilter == filter) {
      return;
    }

    _selectedPackageFilter = filter;
    notifyListeners();
  }
}
