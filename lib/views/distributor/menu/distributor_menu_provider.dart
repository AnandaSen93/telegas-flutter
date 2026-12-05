import 'package:flutter/foundation.dart';

class DistributorMenuProvider extends ChangeNotifier {
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void selectTab(int index) {
    if (index < 0 || index > 3 || _selectedIndex == index) {
      return;
    }

    _selectedIndex = index;
    notifyListeners();
  }
}
