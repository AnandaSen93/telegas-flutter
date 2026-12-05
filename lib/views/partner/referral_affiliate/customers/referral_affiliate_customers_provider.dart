import 'package:flutter/foundation.dart';

class ReferralAffiliateCustomersProvider extends ChangeNotifier {
  String _searchQuery = '';
  int _nextCustomerNumber = 1008;
  final List<ReferralAffiliateCustomer> _customers = List.of(_sampleCustomers);

  String get searchQuery => _searchQuery;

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

  static final _sampleCustomers = [
    ReferralAffiliateCustomer(
      name: 'Akosua Frimpong',
      reference: 'TG-CUS-1003',
      status: AffiliateCustomerStatus.active,
      email: 'akosua.frimpong@example.com',
      phoneNumber: '+233 20 555 1003',
      dateOfBirth: DateTime(1992, 4, 12),
      gender: 'Female',
      estate: 'Sunset Heights 1795677257 (EST-1039)',
      assignedUnit: 'Estate B14',
      addressLine1: '12 Palm Avenue',
      addressLine2: 'Block B, Apartment 3',
      city: 'Accra',
      state: 'Greater Accra',
      pincode: '00233',
      country: 'Ghana',
    ),
    const ReferralAffiliateCustomer(
      name: 'Yaw Owusu',
      reference: 'TG-LEAD-1004',
      note: 'Verification pending',
      status: AffiliateCustomerStatus.pending,
    ),
    const ReferralAffiliateCustomer(
      name: 'Abena Koomson',
      reference: 'TG-CUS-1005',
      status: AffiliateCustomerStatus.active,
    ),
    const ReferralAffiliateCustomer(
      name: 'Nana Osei',
      reference: 'TG-CUS-1006',
      status: AffiliateCustomerStatus.active,
    ),
    const ReferralAffiliateCustomer(
      name: 'Akosua Frimpong',
      reference: 'TG-CUS-1007',
      status: AffiliateCustomerStatus.active,
    ),
  ];
}

class ReferralAffiliateCustomer {
  const ReferralAffiliateCustomer({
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
