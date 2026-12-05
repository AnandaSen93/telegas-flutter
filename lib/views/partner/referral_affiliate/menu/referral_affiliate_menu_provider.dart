import 'package:flutter/foundation.dart';

class ReferralAffiliateMenuProvider extends ChangeNotifier {
  static const tabCount = 4;

  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void selectTab(int index) {
    if (index < 0 || index >= tabCount || index == _selectedIndex) {
      return;
    }

    _selectedIndex = index;
    notifyListeners();
  }
}
