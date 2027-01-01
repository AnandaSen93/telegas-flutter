import 'package:flutter/foundation.dart';

import 'referral_affiliate_customers_api.dart';

class ReferralAffiliateCustomersProvider extends ChangeNotifier {
  String _searchQuery = '';
  int _nextCustomerNumber = 1008;
  final List<ReferralAffiliateCustomer> _customers = [];
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  int _pageSize = 20;
  int _total = 0;
  int _totalPages = 1;
  int _loadGeneration = 0;

  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get page => _page;
  int get pageSize => _pageSize;
  int get total => _total;
  int get totalPages => _totalPages;
  bool get hasPreviousPage => _page > 1;
  bool get hasNextPage => _page < _totalPages;

  Future<void> loadCustomers(
    ReferralAffiliateCustomersApi api, {
    required String? accessToken,
    int page = 1,
  }) async {
    if (accessToken == null || accessToken.trim().isEmpty) {
      _error = 'Your login session has expired. Please sign in again.';
      notifyListeners();
      return;
    }
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    final generation = ++_loadGeneration;
    notifyListeners();
    try {
      final result = await api.getCustomers(
        accessToken: accessToken,
        page: page,
        pageSize: _pageSize,
      );
      if (generation != _loadGeneration) return;
      _page = result.page;
      _pageSize = result.pageSize;
      _total = result.total;
      _totalPages = result.totalPages;
      _customers
        ..clear()
        ..addAll(
          result.items.map(
            (item) => ReferralAffiliateCustomer(
              id: item.id,
              name: item.name,
              reference: 'TG-CUS-${item.id}',
              status: item.status.toUpperCase() == 'PENDING_VERIFICATION'
                  ? AffiliateCustomerStatus.pending
                  : AffiliateCustomerStatus.active,
              note: item.referralStatus.isEmpty ? null : item.referralStatus,
              email: item.email,
              phoneNumber: item.phone,
              alternatePhone: item.alternatePhone,
              dateOfBirth: item.dateOfBirth,
              gender: item.gender,
              addressLine1: item.addressLine1,
              addressLine2: item.addressLine2,
              city: item.city,
              state: item.state,
              pincode: item.postalCode,
              country: item.country,
            ),
          ),
        );
    } on Exception catch (error) {
      if (generation == _loadGeneration) _error = error.toString();
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> reload(ReferralAffiliateCustomersApi api, String? accessToken) =>
      loadCustomers(api, accessToken: accessToken, page: _page);

  Future<void> loadPage(
    ReferralAffiliateCustomersApi api,
    String? accessToken,
    int page,
  ) => loadCustomers(api, accessToken: accessToken, page: page);

  List<ReferralAffiliateCustomer> get customers {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return List.unmodifiable(_customers);
    }

    return _customers
        .where(
          (customer) =>
              customer.name.toLowerCase().contains(query) ||
              customer.reference.toLowerCase().contains(query) ||
              (customer.note?.toLowerCase().contains(query) ?? false),
        )
        .toList(growable: false);
  }

  void addCustomer(ReferralAffiliateCustomer customer) {
    _customers.add(
      customer.copyWith(reference: 'TG-LEAD-${_nextCustomerNumber++}'),
    );
    notifyListeners();
  }

  void updateCustomer(ReferralAffiliateCustomer customer) {
    final index = _customers.indexWhere(
      (existing) => existing.reference == customer.reference,
    );
    if (index == -1) {
      return;
    }

    _customers[index] = customer;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }

    _searchQuery = query;
    notifyListeners();
  }
}

class ReferralAffiliateCustomer {
  const ReferralAffiliateCustomer({
    this.id,
    required this.name,
    required this.reference,
    required this.status,
    this.note,
    this.email,
    this.phoneNumber,
    this.alternatePhone,
    this.dateOfBirth,
    this.gender,
    this.estate,
    this.assignedUnit,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.pincode,
    this.country,
  });

  final int? id;
  final String name;
  final String reference;
  final String? note;
  final AffiliateCustomerStatus status;
  final String? email;
  final String? phoneNumber;
  final String? alternatePhone;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? estate;
  final String? assignedUnit;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? pincode;
  final String? country;

  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  ReferralAffiliateCustomer copyWith({String? reference}) =>
      ReferralAffiliateCustomer(
        id: id,
        name: name,
        reference: reference ?? this.reference,
        status: status,
        note: note,
        email: email,
        phoneNumber: phoneNumber,
        alternatePhone: alternatePhone,
        dateOfBirth: dateOfBirth,
        gender: gender,
        estate: estate,
        assignedUnit: assignedUnit,
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        city: city,
        state: state,
        pincode: pincode,
        country: country,
      );
}

enum AffiliateCustomerStatus { active, pending }
