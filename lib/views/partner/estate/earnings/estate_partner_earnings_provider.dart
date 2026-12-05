import 'package:flutter/foundation.dart';

enum EstateEarningsFilter { all, commissions, settlements }

enum EstateEarningType { commission, settlement }

class EstatePartnerEarning {
  const EstatePartnerEarning({
    required this.type,
    required this.title,
    required this.reference,
    required this.date,
    required this.amount,
    required this.status,
    this.unit,
  });

  final EstateEarningType type;
  final String title;
  final String reference;
  final String date;
  final String amount;
  final String status;
  final String? unit;
}

class EstatePartnerEarningsProvider extends ChangeNotifier {
  EstateEarningsFilter _selectedFilter = EstateEarningsFilter.all;
  String _searchQuery = '';

  EstateEarningsFilter get selectedFilter => _selectedFilter;
  String get searchQuery => _searchQuery;

  List<EstatePartnerEarning> get visibleEarnings {
    final query = _searchQuery.trim().toLowerCase();
    return _earnings
        .where((earning) {
          final matchesFilter =
              _selectedFilter == EstateEarningsFilter.all ||
              (_selectedFilter == EstateEarningsFilter.commissions &&
                  earning.type == EstateEarningType.commission) ||
              (_selectedFilter == EstateEarningsFilter.settlements &&
                  earning.type == EstateEarningType.settlement);
          final matchesSearch =
              query.isEmpty ||
              [
                earning.title,
                earning.unit,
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

  void selectFilter(EstateEarningsFilter filter) {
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
    EstatePartnerEarning(
      type: EstateEarningType.commission,
      title: 'Cantonments Gardens',
      unit: 'Estate B14',
      reference: 'TG-COM-1048',
      date: '22 Sep 2026',
      amount: 'GH¢ 180.00',
      status: 'Total',
    ),
    EstatePartnerEarning(
      type: EstateEarningType.commission,
      title: 'Cantonments Gardens',
      unit: 'Estate C08',
      reference: 'TG-COM-1047',
      date: '21 Sep 2026',
      amount: 'GH¢ 180.00',
      status: 'Pending',
    ),
    EstatePartnerEarning(
      type: EstateEarningType.settlement,
      title: 'Estate Commission Settlement',
      reference: 'TG-SET-0881',
      date: '20 Sep 2026',
      amount: 'GH¢ 2840.00',
      status: 'Total',
    ),
    EstatePartnerEarning(
      type: EstateEarningType.settlement,
      title: 'Pending Bank Settlement',
      reference: 'TG-SET-0882',
      date: '25 Sep 2026',
      amount: 'GH¢ 1425.00',
      status: 'Total',
    ),
  ];
}
