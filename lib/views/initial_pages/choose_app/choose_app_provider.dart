import 'package:flutter/foundation.dart';

class ChooseAppProvider extends ChangeNotifier {
  static const customerApp = 'Customer';
  static const partnerApp = 'Partner / Affiliate';
  static const estateManagerApp = 'Estate Manager';
  static const distributorApp = 'Distributor';
  static const technicianApp = 'Technician';
 

  static const availableApps = [
    customerApp,
    partnerApp,
    estateManagerApp,
    distributorApp,
    technicianApp,
   
  ];

  String? _selectedApp;

  String? get selectedApp => _selectedApp;

  void selectApp(String app) {
    if (_selectedApp == app) {
      return;
    }

    _selectedApp = app;
    notifyListeners();
  }
}
