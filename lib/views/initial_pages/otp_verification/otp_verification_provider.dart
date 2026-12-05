import 'dart:async';

import 'package:flutter/foundation.dart';

enum OtpVerificationResult { verified, invalidFormat, incorrect, expired }

class OtpVerificationProvider extends ChangeNotifier {
  static const demoCode = '123456';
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

  OtpVerificationResult verifyCode(String code) {
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      return OtpVerificationResult.invalidFormat;
    }
    if (isExpired) {
      return OtpVerificationResult.expired;
    }
    if (code != demoCode) {
      return OtpVerificationResult.incorrect;
    }
    return OtpVerificationResult.verified;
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
