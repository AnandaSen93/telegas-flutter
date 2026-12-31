import 'package:flutter/foundation.dart';

import 'estate_partner_estates_api.dart';

enum EstateUnitStatus { occupied, pending, vacant }

class EstateHousingUnit {
  const EstateHousingUnit({
    required this.unitNumber,
    required this.description,
    required this.status,
    this.id,
    this.estateCode = '',
    this.contactPerson = '',
    this.contactPhone = '',
    this.contactEmail = '',
    this.address = '',
    this.city = '',
    this.region = '',
    this.postalCode = '',
    this.country = '',
    this.customerCount = 0,
    this.resident,
    this.apiStatus,
  });

  factory EstateHousingUnit.fromEstate(EstateManagerEstate estate) {
    final status = switch (estate.status.trim().toUpperCase()) {
      'ACTIVE' || 'OCCUPIED' => EstateUnitStatus.occupied,
      'PENDING' => EstateUnitStatus.pending,
      _ => EstateUnitStatus.vacant,
    };
    final details = [
      estate.location,
      '${estate.customerCount} ${estate.customerCount == 1 ? 'customer' : 'customers'}',
    ].where((part) => part.isNotEmpty).join(' · ');
    final contactPerson = estate.contactPerson?.trim();

    return EstateHousingUnit(
      id: estate.id,
      unitNumber: estate.estateName,
      description: details,
      estateCode: estate.estateCode,
      contactPerson: estate.contactPerson ?? '',
      contactPhone: estate.contactPhone,
      contactEmail: estate.contactEmail,
      address: estate.address,
      city: estate.city,
      region: estate.region,
      postalCode: estate.postalCode,
      country: estate.country,
      customerCount: estate.customerCount,
      resident: contactPerson == null || contactPerson.isEmpty
          ? null
          : contactPerson,
      status: status,
      apiStatus: estate.status,
    );
  }

  final int? id;
  final String unitNumber;
  final String description;
  final String estateCode;
  final String contactPerson;
  final String contactPhone;
  final String contactEmail;
  final String address;
  final String city;
  final String region;
  final String postalCode;
  final String country;
  final int customerCount;
  final String? resident;
  final EstateUnitStatus status;
  final String? apiStatus;

  String get statusLabel {
    final serverStatus = apiStatus?.trim();
    if (serverStatus != null && serverStatus.isNotEmpty) {
      return serverStatus
          .toLowerCase()
          .split('_')
          .where((part) => part.isNotEmpty)
          .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
          .join(' ');
    }
    return switch (status) {
      EstateUnitStatus.occupied => 'Occupied',
      EstateUnitStatus.pending => 'Pending',
      EstateUnitStatus.vacant => 'Vacant',
    };
  }
}

class EstatePartnerUnitsProvider extends ChangeNotifier {
  static const pageSize = 20;

  List<EstateHousingUnit> _pageItems = const [];
  String _searchQuery = '';
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  int _total = 0;
  int _page = 1;
  int _totalPages = 1;
  int _requestedPage = 1;
  int _loadGeneration = 0;

  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  int get total => _total;
  int get page => _page;
  int get totalPages => _totalPages;
  int get requestedPage => _requestedPage;
  bool get canGoToPreviousPage => _page > 1;
  bool get canGoToNextPage => _page < _totalPages;

  List<EstateHousingUnit> get units {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_pageItems);

    return _pageItems
        .where(
          (unit) =>
              unit.unitNumber.toLowerCase().contains(query) ||
              (unit.resident?.toLowerCase().contains(query) ?? false) ||
              unit.description.toLowerCase().contains(query) ||
              unit.statusLabel.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  Future<void> loadPage(
    EstatePartnerEstatesApi api, {
    required String? accessToken,
    int page = 1,
    bool forceReload = false,
  }) async {
    if ((_isLoading && !forceReload) ||
        (!forceReload && _hasLoaded && page == _page)) {
      return;
    }
    if (accessToken == null || accessToken.trim().isEmpty) {
      _error = 'Your login session has expired. Please sign in again.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    _requestedPage = page;
    final generation = ++_loadGeneration;
    notifyListeners();
    try {
      final response = await api.getEstates(
        accessToken: accessToken,
        page: page,
        pageSize: pageSize,
      );
      if (generation != _loadGeneration) return;
      _pageItems = response.items
          .map(EstateHousingUnit.fromEstate)
          .toList(growable: false);
      _total = response.total;
      _page = response.page;
      _totalPages = response.totalPages;
      _requestedPage = response.page;
      _hasLoaded = true;
    } on Exception catch (error) {
      if (generation == _loadGeneration) _error = error.toString();
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) {
      return;
    }
    _searchQuery = value;
    notifyListeners();
  }
}
