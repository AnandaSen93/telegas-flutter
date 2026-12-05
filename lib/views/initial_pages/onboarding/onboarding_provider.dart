import 'package:flutter/foundation.dart';

class OnboardingProvider extends ChangeNotifier {
  static const int pageCount = 3;

  int _currentPage = 0;

  int get currentPage => _currentPage;
  bool get isLastPage => _currentPage == pageCount - 1;

  void setCurrentPage(int page) {
    if (page < 0 || page >= pageCount || page == _currentPage) {
      return;
    }

    _currentPage = page;
    notifyListeners();
  }
}
