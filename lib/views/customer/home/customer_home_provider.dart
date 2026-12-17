import 'package:flutter/foundation.dart';

import '../../shared/api/api_exception.dart';
import 'customer_home_api.dart';

class CustomerHomeProvider extends ChangeNotifier {
  static const refillThreshold = 30.0;

  bool _hasPurchasedProducts = false;
  bool _isLoadingHomepage = false;
  bool _hasLoadedHomepage = false;
  String? _homepageError;
  List<CustomerHomePackage> _purchasedPackages = const [];
  List<CustomerHomePackage> _availablePackages = const [];
  CustomerHomeOrder? _latestOrder;
  String _selectedPackageFilter = 'All';
  double _remainingPercentage = 0;
  String? _selectedPackageKey;
  final Map<String, CustomerHomeDevice> _devicesByPackage = {};
  final Map<String, String> _macAddressesByPackage = {};
  int _loadGeneration = 0;
  int _purchaseGeneration = 0;
  int? _purchasingPackageId;

  bool get hasPurchasedProducts => _hasPurchasedProducts;
  bool get isLoadingHomepage => _isLoadingHomepage;
  bool get hasLoadedHomepage => _hasLoadedHomepage;
  String? get homepageError => _homepageError;
  List<CustomerHomePackage> get purchasedPackages =>
      List.unmodifiable(_purchasedPackages);
  List<CustomerHomePackage> get availablePackages =>
      List.unmodifiable(_availablePackages);
  CustomerHomeOrder? get latestOrder => _latestOrder;
  String get selectedPackageFilter => _selectedPackageFilter;
  double get remainingPercentage => _remainingPercentage;
  String? get selectedPackageKey => _selectedPackageKey;
  int? get purchasingPackageId => _purchasingPackageId;
  bool get isPurchasingPackage => _purchasingPackageId != null;
  CustomerHomePackage? get selectedPackage {
    final selectedKey = _selectedPackageKey;
    if (selectedKey == null) return null;
    for (final package in _purchasedPackages) {
      if (package.selectionKey == selectedKey) return package;
    }
    return null;
  }

  CustomerHomeDevice? get selectedDevice =>
      _devicesByPackage[_selectedPackageKey];
  String get selectedDeviceId => selectedDevice?.id ?? '';
  String? get selectedMacAddress => _selectedPackageKey == null
      ? null
      : selectedDevice?.macAddress ??
            _macAddressesByPackage[_selectedPackageKey];

  Future<void> loadHomepage(
    CustomerHomeApi api, {
    required String? accessToken,
    bool forceReload = false,
  }) async {
    if (_isLoadingHomepage || (!forceReload && _hasLoadedHomepage)) return;
    if (accessToken == null || accessToken.trim().isEmpty) {
      _homepageError = 'Your login session has expired. Please sign in again.';
      notifyListeners();
      return;
    }

    _isLoadingHomepage = true;
    _homepageError = null;
    final loadGeneration = _loadGeneration;
    notifyListeners();
    try {
      final response = await api.getHomepage(accessToken: accessToken);
      if (loadGeneration != _loadGeneration) return;
      _purchasedPackages = response.purchased;
      _availablePackages = response.notPurchased;
      _latestOrder = response.latestOrder;
      _hasPurchasedProducts = _purchasedPackages.isNotEmpty;
      _devicesByPackage
        ..clear()
        ..addEntries(
          _purchasedPackages
              .where((package) => package.device != null)
              .map(
                (package) => MapEntry(
                  package.selectionKey,
                  _mapDevice(package.device!, package.selectionKey),
                ),
              ),
        );
      final selectedPackageKey = _selectedPackageKey;
      _selectedPackageKey =
          _purchasedPackages.any(
            (package) => package.selectionKey == selectedPackageKey,
          )
          ? selectedPackageKey
          : _purchasedPackages.isEmpty
          ? null
          : _purchasedPackages.first.selectionKey;
      _remainingPercentage = selectedDevice?.remainingPercentage ?? 0;
      _hasLoadedHomepage = true;
    } on Exception catch (error) {
      if (loadGeneration != _loadGeneration) return;
      _homepageError = error.toString();
    } finally {
      if (loadGeneration == _loadGeneration) {
        _isLoadingHomepage = false;
        notifyListeners();
      }
    }
  }

  Future<void> purchasePackage(
    CustomerHomeApi api, {
    required int packageId,
    required String? accessToken,
  }) async {
    if (_purchasingPackageId != null) {
      throw const ApiException(
        message: 'Another package purchase is already in progress.',
      );
    }
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Your login session has expired. Please sign in again.',
      );
    }

    final purchaseGeneration = _purchaseGeneration;
    _purchasingPackageId = packageId;
    notifyListeners();
    try {
      await api.purchasePackage(packageId: packageId, accessToken: accessToken);
      if (purchaseGeneration != _purchaseGeneration) return;
      _hasLoadedHomepage = false;
      await loadHomepage(api, accessToken: accessToken);
    } finally {
      if (purchaseGeneration == _purchaseGeneration) {
        _purchasingPackageId = null;
        notifyListeners();
      }
    }
  }

  Future<void> assignMacAddress(
    CustomerHomeApi api, {
    required String packageKey,
    required String macAddress,
    required String? accessToken,
  }) async {
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Your login session has expired. Please sign in again.',
      );
    }
    CustomerHomePackage? package;
    for (final item in _purchasedPackages) {
      if (item.selectionKey == packageKey) {
        package = item;
        break;
      }
    }
    final subscriptionId = package?.subscriptionId;
    if (subscriptionId == null) {
      throw const ApiException(
        message: 'Unable to find the subscription for this package.',
      );
    }

    final loadGeneration = _loadGeneration;
    await api.assignIotDevice(
      macAddress: macAddress,
      subscriptionId: subscriptionId,
      accessToken: accessToken,
    );
    if (loadGeneration != _loadGeneration) return;
    setMacAddress(packageKey, macAddress);
    _hasLoadedHomepage = false;
    await loadHomepage(api, accessToken: accessToken);
  }

  void clearSessionData() {
    _loadGeneration++;
    _purchaseGeneration++;
    _purchasingPackageId = null;
    _hasPurchasedProducts = false;
    _isLoadingHomepage = false;
    _hasLoadedHomepage = false;
    _homepageError = null;
    _purchasedPackages = const [];
    _availablePackages = const [];
    _latestOrder = null;
    _selectedPackageFilter = 'All';
    _remainingPercentage = 0;
    _selectedPackageKey = null;
    _devicesByPackage.clear();
    _macAddressesByPackage.clear();
    notifyListeners();
  }

  CustomerHomeDevice _mapDevice(
    CustomerHomeIotDevice device,
    String packageKey,
  ) {
    return CustomerHomeDevice(
      id: device.id,
      name: device.name,
      address: device.address,
      batteryVoltage: device.batteryVoltage,
      batteryHealth: 'Health: ${device.batteryStatus}',
      signalQuality: device.signalQuality,
      signalThreshold: device.signalThreshold,
      remainingPercentage: device.remainingPercentage,
      currentLevel: device.currentLevel,
      lastTelemetry: device.lastTelemetry,
      macAddress: device.macAddress ?? _macAddressesByPackage[packageKey],
    );
  }

  void selectPackage(String packageKey) {
    if (_selectedPackageKey == packageKey ||
        !_purchasedPackages.any(
          (package) => package.selectionKey == packageKey,
        )) {
      return;
    }
    _selectedPackageKey = packageKey;
    _remainingPercentage = selectedDevice?.remainingPercentage ?? 0;
    notifyListeners();
  }

  void setMacAddress(String packageKey, String macAddress) {
    if (!_purchasedPackages.any(
      (package) => package.selectionKey == packageKey,
    )) {
      return;
    }

    _macAddressesByPackage[packageKey] = macAddress;
    final device = _devicesByPackage[packageKey];
    if (device != null) {
      _devicesByPackage[packageKey] = device.copyWith(macAddress: macAddress);
    }
    notifyListeners();
  }

  void setPackageFilter(String filter) {
    if (!const ['All', 'Gas', 'Water', 'Water + Gas'].contains(filter) ||
        _selectedPackageFilter == filter) {
      return;
    }

    _selectedPackageFilter = filter;
    notifyListeners();
  }
}

class CustomerHomeDevice {
  const CustomerHomeDevice({
    required this.id,
    required this.name,
    required this.address,
    required this.batteryVoltage,
    required this.batteryHealth,
    required this.signalQuality,
    required this.signalThreshold,
    required this.remainingPercentage,
    required this.currentLevel,
    required this.lastTelemetry,
    this.macAddress,
  });

  final String id;
  final String name;
  final String address;
  final String batteryVoltage;
  final String batteryHealth;
  final String signalQuality;
  final String signalThreshold;
  final double remainingPercentage;
  final String currentLevel;
  final String lastTelemetry;
  final String? macAddress;

  CustomerHomeDevice copyWith({String? macAddress}) {
    return CustomerHomeDevice(
      id: id,
      name: name,
      address: address,
      batteryVoltage: batteryVoltage,
      batteryHealth: batteryHealth,
      signalQuality: signalQuality,
      signalThreshold: signalThreshold,
      remainingPercentage: remainingPercentage,
      currentLevel: currentLevel,
      lastTelemetry: lastTelemetry,
      macAddress: macAddress,
    );
  }
}
