import 'dart:async';

import 'package:flutter/foundation.dart';

class OtpVerificationProvider extends ChangeNotifier {
  static const _expiryDuration = Duration(minutes: 10);

  Timer? _timer;
  int _remainingSeconds = _expiryDuration.inSeconds;

  OtpVerificationProvider() {
    _startTimer();
  }

  int get remainingSeconds => _remainingSeconds;
  bool get isExpired => _remainingSeconds == 0;

  String get formattedExpiry {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void resendCode() {
    _timer?.cancel();
    _remainingSeconds = _expiryDuration.inSeconds;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
      }

      if (_remainingSeconds == 0) {
        timer.cancel();
      }

      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
