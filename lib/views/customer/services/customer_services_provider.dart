import 'package:flutter/foundation.dart';

enum UtilityType { gas, water, waterAndGas }

class CustomerServicesProvider extends ChangeNotifier {
  static const deliveryTimeSlots = [
    '9:00 AM - 12:00 PM',
    '12:00 PM - 3:00 PM',
    '3:00 PM - 6:00 PM',
  ];

  UtilityType _selectedUtility = UtilityType.gas;
  int _quantity = 1;
  DateTime? _selectedDeliveryDate;
  int? _selectedTimeSlot;

  UtilityType get selectedUtility => _selectedUtility;
  int get quantity => _quantity;
  DateTime? get selectedDeliveryDate => _selectedDeliveryDate;
  int? get selectedTimeSlot => _selectedTimeSlot;
  bool get hasDeliverySelection =>
      _selectedDeliveryDate != null && _selectedTimeSlot != null;

  void clearSessionData() {
    _selectedUtility = UtilityType.gas;
    _quantity = 1;
    _selectedDeliveryDate = null;
    _selectedTimeSlot = null;
    notifyListeners();
  }

  void selectUtility(UtilityType utility) {
    if (_selectedUtility == utility) {
      return;
    }

    _selectedUtility = utility;
    notifyListeners();
  }

  void incrementQuantity() {
    _quantity++;
    notifyListeners();
  }

  void decrementQuantity() {
    if (_quantity == 1) {
      return;
    }

    _quantity--;
    notifyListeners();
  }

  void selectDeliveryDate(DateTime date) {
    final selectedDate = DateTime(date.year, date.month, date.day);
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    if (!selectedDate.isAfter(todayOnly)) {
      throw ArgumentError.value(date, 'date', 'Must be a future date.');
    }
    if (_selectedDeliveryDate == selectedDate) {
      return;
    }

    _selectedDeliveryDate = selectedDate;
    _selectedTimeSlot = null;
    notifyListeners();
  }

  void selectTimeSlot(int index) {
    if (_selectedDeliveryDate == null ||
        index < 0 ||
        index >= deliveryTimeSlots.length ||
        _selectedTimeSlot == index) {
      return;
    }

    _selectedTimeSlot = index;
    notifyListeners();
  }
}
