import 'dart:async';

import 'package:flutter/foundation.dart';

class AppFlowProvider extends ChangeNotifier {
  Timer? _splashTimer;
  bool _isSplashComplete = false;

  bool get isSplashComplete => _isSplashComplete;

  void startSplashTimer({required VoidCallback onComplete}) {
    if (_splashTimer != null || _isSplashComplete) {
      return;
    }

    _splashTimer = Timer(const Duration(seconds: 2), () {
      _isSplashComplete = true;
      _splashTimer = null;
      notifyListeners();
      onComplete();
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }
}
