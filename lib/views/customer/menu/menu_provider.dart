import 'package:flutter/foundation.dart';

class MenuProvider extends ChangeNotifier {
  static const tabCount = 4;

  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void clearSessionData() {
    if (_selectedIndex == 0) return;
    _selectedIndex = 0;
    notifyListeners();
  }

  void selectTab(int index) {
    if (index < 0 || index >= tabCount || index == _selectedIndex) {
      return;
    }

    _selectedIndex = index;
    notifyListeners();
  }
}
