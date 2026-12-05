import 'package:flutter/foundation.dart';

class RegisterProvider extends ChangeNotifier {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _termsAccepted = false;

  bool get isPasswordVisible => _isPasswordVisible;
  bool get isConfirmPasswordVisible => _isConfirmPasswordVisible;
  bool get termsAccepted => _termsAccepted;

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
    notifyListeners();
  }

  void setTermsAccepted(bool accepted) {
    if (_termsAccepted == accepted) {
      return;
    }

    _termsAccepted = accepted;
    notifyListeners();
  }
}
