import 'package:flutter/foundation.dart';

import 'customer_services_api.dart';

enum UtilityType { gas, water, waterAndGas }

class CustomerServicesProvider extends ChangeNotifier {
  bool _isLoadingActivePackages = false;
  bool _hasLoadedActivePackages = false;
  String? _activePackagesError;
  List<CustomerRefillSubscription> _activePackages = const [];
  int? _selectedSubscriptionId;
  int? _selectedVariantId;
  int _quantity = 1;
  DateTime? _selectedDeliveryDate;
  int? _selectedTimeSlot;
  bool _isLoadingDeliveryTimeslots = false;
  String? _deliveryTimeslotsError;
  List<CustomerDeliveryTimeslot> _deliveryTimeslots = const [];
  DateTime? _deliveryTimeslotsDate;
  int _loadGeneration = 0;
  int _timeslotsGeneration = 0;

  bool get isLoadingActivePackages => _isLoadingActivePackages;
  bool get hasLoadedActivePackages => _hasLoadedActivePackages;
  String? get activePackagesError => _activePackagesError;
  List<CustomerRefillSubscription> get activePackages =>
      List.unmodifiable(_activePackages);
  CustomerRefillSubscription? get selectedSubscription {
    final selectedId = _selectedSubscriptionId;
    if (selectedId != null) {
      for (final item in _activePackages) {
        if (item.subscriptionId == selectedId) return item;
      }
    }
    return _activePackages.isEmpty ? null : _activePackages.first;
  }

  CustomerProductVariant? get selectedVariant {
    final selectedId = _selectedVariantId;
    final variants = selectedSubscription?.product.variations ?? const [];
    if (selectedId != null) {
      for (final variant in variants) {
        if (variant.id == selectedId) return variant;
      }
    }
    return variants.isEmpty ? null : variants.first;
  }

  int get quantity => _quantity;
  DateTime? get selectedDeliveryDate => _selectedDeliveryDate;
  int? get selectedTimeSlot => _selectedTimeSlot;
  bool get isLoadingDeliveryTimeslots => _isLoadingDeliveryTimeslots;
  String? get deliveryTimeslotsError => _deliveryTimeslotsError;
  List<CustomerDeliveryTimeslot> get deliveryTimeslots =>
      List.unmodifiable(_deliveryTimeslots);
  bool get hasDeliverySelection =>
      _selectedDeliveryDate != null && _selectedTimeSlot != null;

  Future<void> loadActivePackages(
    CustomerServicesApi api, {
    required String? accessToken,
    bool forceReload = false,
  }) async {
    if (_isLoadingActivePackages ||
        (!forceReload && _hasLoadedActivePackages)) {
      return;
    }
    if (accessToken == null || accessToken.trim().isEmpty) {
      _activePackagesError =
          'Your login session has expired. Please sign in again.';
      notifyListeners();
      return;
    }

    _isLoadingActivePackages = true;
    _activePackagesError = null;
    final loadGeneration = _loadGeneration;
    final previousSubscriptionId = _selectedSubscriptionId;
    final previousVariantId = _selectedVariantId;
    notifyListeners();
    try {
      final response = await api.getActiveRefills(accessToken: accessToken);
      if (loadGeneration != _loadGeneration) return;
      _activePackages = response.items;
      CustomerRefillSubscription? selected;
      for (final item in _activePackages) {
        if (item.subscriptionId == previousSubscriptionId) {
          selected = item;
          break;
        }
      }
      final subscription =
          selected ?? (_activePackages.isEmpty ? null : _activePackages.first);
      _selectedSubscriptionId = subscription?.subscriptionId;
      final variants = subscription?.product.variations ?? const [];
      for (final variant in variants) {
        if (variant.id == previousVariantId) {
          _selectedVariantId = variant.id;
          break;
        }
      }
      _selectedVariantId ??= variants.isEmpty ? null : variants.first.id;
      _hasLoadedActivePackages = true;
    } on Exception catch (error) {
      if (loadGeneration != _loadGeneration) return;
      _activePackagesError = error.toString();
    } finally {
      if (loadGeneration == _loadGeneration) {
        _isLoadingActivePackages = false;
        notifyListeners();
      }
    }
  }

  void clearSessionData() {
    _loadGeneration++;
    _timeslotsGeneration++;
    _isLoadingActivePackages = false;
    _hasLoadedActivePackages = false;
    _activePackagesError = null;
    _activePackages = const [];
    _selectedSubscriptionId = null;
    _selectedVariantId = null;
    _quantity = 1;
    _selectedDeliveryDate = null;
    _selectedTimeSlot = null;
    _isLoadingDeliveryTimeslots = false;
    _deliveryTimeslotsError = null;
    _deliveryTimeslots = const [];
    _deliveryTimeslotsDate = null;
    notifyListeners();
  }

  void selectSubscription(int subscriptionId) {
    CustomerRefillSubscription? subscription;
    for (final item in _activePackages) {
      if (item.subscriptionId == subscriptionId) {
        subscription = item;
        break;
      }
    }
    if (subscription == null || _selectedSubscriptionId == subscriptionId) {
      return;
    }

    _selectedSubscriptionId = subscriptionId;
    _selectedVariantId = subscription.product.variations.isEmpty
        ? null
        : subscription.product.variations.first.id;
    notifyListeners();
  }

  void selectVariant(int variantId) {
    final selected = selectedSubscription;
    if (selected == null ||
        !selected.product.variations.any(
          (variant) => variant.id == variantId,
        ) ||
        _selectedVariantId == variantId) {
      return;
    }

    _selectedVariantId = variantId;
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

  Future<void> selectDeliveryDate(
    CustomerServicesApi api,
    DateTime date, {
    required String? accessToken,
  }) async {
    final selectedDate = DateTime(date.year, date.month, date.day);
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    if (!selectedDate.isAfter(todayOnly)) {
      throw ArgumentError.value(date, 'date', 'Must be a future date.');
    }
    if (_isLoadingDeliveryTimeslots &&
        _sameDate(_selectedDeliveryDate, selectedDate)) {
      return;
    }
    if (_sameDate(_deliveryTimeslotsDate, selectedDate) &&
        _deliveryTimeslotsError == null) {
      return;
    }

    _selectedDeliveryDate = selectedDate;
    _selectedTimeSlot = null;
    _deliveryTimeslots = const [];
    _deliveryTimeslotsDate = null;
    _deliveryTimeslotsError = null;
    _isLoadingDeliveryTimeslots = true;
    final generation = ++_timeslotsGeneration;
    notifyListeners();

    if (accessToken == null || accessToken.trim().isEmpty) {
      _deliveryTimeslotsError =
          'Your login session has expired. Please sign in again.';
      _isLoadingDeliveryTimeslots = false;
      notifyListeners();
      return;
    }

    try {
      final response = await api.getDeliveryTimeslots(
        date: selectedDate,
        accessToken: accessToken,
      );
      if (generation != _timeslotsGeneration) return;
      _deliveryTimeslotsDate = selectedDate;
      _deliveryTimeslots = response.dayEnabled
          ? response.slots
                .where((timeslot) => timeslot.status)
                .toList(growable: false)
          : const [];
    } on Exception catch (error) {
      if (generation != _timeslotsGeneration) return;
      _deliveryTimeslotsError = error.toString();
    } finally {
      if (generation == _timeslotsGeneration) {
        _isLoadingDeliveryTimeslots = false;
        notifyListeners();
      }
    }
  }

  void selectTimeSlot(int id) {
    if (_selectedDeliveryDate == null ||
        !_deliveryTimeslots.any(
          (timeslot) => timeslot.id == id && timeslot.status,
        ) ||
        _selectedTimeSlot == id) {
      return;
    }

    _selectedTimeSlot = id;
    notifyListeners();
  }

  static bool _sameDate(DateTime? first, DateTime second) =>
      first != null &&
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
