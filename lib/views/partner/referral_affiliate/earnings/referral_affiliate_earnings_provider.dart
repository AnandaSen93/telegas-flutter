import 'package:flutter/foundation.dart';

enum AffiliateEarningsFilter { all, commissions, settlements }

enum AffiliateEarningType { commission, settlement }

class ReferralAffiliateEarningsProvider extends ChangeNotifier {
  AffiliateEarningsFilter _selectedFilter = AffiliateEarningsFilter.all;
  String _searchQuery = '';

  AffiliateEarningsFilter get selectedFilter => _selectedFilter;
  String get searchQuery => _searchQuery;

  List<ReferralAffiliateEarning> get visibleEarnings {
    final query = _searchQuery.trim().toLowerCase();

    return _earnings
        .where((earning) {
          final matchesFilter =
              _selectedFilter == AffiliateEarningsFilter.all ||
              (_selectedFilter == AffiliateEarningsFilter.commissions &&
                  earning.type == AffiliateEarningType.commission) ||
              (_selectedFilter == AffiliateEarningsFilter.settlements &&
                  earning.type == AffiliateEarningType.settlement);
          final matchesSearch =
              query.isEmpty ||
              [
                earning.title,
                earning.customerReference,
                earning.reference,
                earning.date,
                earning.amount,
                earning.status,
              ].whereType<String>().any(
                (value) => value.toLowerCase().contains(query),
              );
          return matchesFilter && matchesSearch;
        })
        .toList(growable: false);
  }

  void selectFilter(AffiliateEarningsFilter filter) {
    if (_selectedFilter == filter) {
      return;
    }

    _selectedFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }

    _searchQuery = query;
    notifyListeners();
  }

  static const _earnings = [
    ReferralAffiliateEarning(
      type: AffiliateEarningType.commission,
      title: 'Abena Koomson',
      customerReference: 'TG-CUS-1007',
      reference: 'TG-COM-1048',
      date: '22 Sep 2026',
      amount: 'GH¢180.00',
      status: 'Total',
    ),
    ReferralAffiliateEarning(
      type: AffiliateEarningType.commission,
      title: 'Abena Koomson',
      customerReference: 'TG-CUS-1007',
      reference: 'TG-COM-1048',
      date: '22 Sep 2026',
      amount: 'GH¢180.00',
      status: 'Total',
    ),
    ReferralAffiliateEarning(
      type: AffiliateEarningType.settlement,
      title: 'Referral commission settlement',
      reference: 'TG-SET-0881',
      date: '20 Sep 2026',
      amount: 'GH¢9,860.00',
      status: 'Paid',
    ),
    ReferralAffiliateEarning(
      type: AffiliateEarningType.settlement,
      title: 'Pending bank settlement',
      reference: 'TG-SET-0882',
      date: '25 Sep 2026',
      amount: 'GH¢3,240.00',
      status: 'Pending',
    ),
  ];
}

class ReferralAffiliateEarning {
  const ReferralAffiliateEarning({
    required this.type,
    required this.title,
    required this.reference,
    required this.date,
    required this.amount,
    required this.status,
    this.customerReference,
  });

  final AffiliateEarningType type;
  final String title;
  final String? customerReference;
  final String reference;
  final String date;
  final String amount;
  final String status;
}
