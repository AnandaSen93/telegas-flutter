import 'package:flutter/foundation.dart';

import 'estate_partner_earnings_api.dart';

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
  bool _isLoading = false;
  String? _error;
  EstateEarningsResponse? _response;
  int _loadGeneration = 0;

  EstateEarningsFilter get selectedFilter => _selectedFilter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get totalCommission =>
      'GH¢ ${(_response?.totalCommission ?? 0).toStringAsFixed(2)}';
  String get pendingSettlement =>
      'GH¢ ${(_response?.pendingSettlement ?? 0).toStringAsFixed(2)}';

  Future<void> loadEarnings(
    EstatePartnerEarningsApi api, {
    required String? accessToken,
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
      final response = await api.getEarnings(accessToken: accessToken);
      if (generation != _loadGeneration) return;
      _response = response;
    } on Exception catch (error) {
      if (generation == _loadGeneration) _error = error.toString();
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  List<EstatePartnerEarning> get visibleEarnings {
    final query = _searchQuery.trim().toLowerCase();
    final earnings =
        _response?.logs.map(_mapLog).toList(growable: false) ??
        const <EstatePartnerEarning>[];
    return earnings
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

  static EstatePartnerEarning _mapLog(EstateEarningLog log) {
    final isSettlement = log.logType.toUpperCase() == 'SETTLEMENT';
    return EstatePartnerEarning(
      type: isSettlement
          ? EstateEarningType.settlement
          : EstateEarningType.commission,
      title: isSettlement
          ? 'Estate commission settlement'
          : log.customerName ?? 'Estate commission',
      unit: log.estateId == null ? null : 'Estate ${log.estateId}',
      reference: '${isSettlement ? 'TG-SET' : 'TG-COM'}-${log.id}',
      date: _formatDate(log.dateTime),
      amount: 'GH¢ ${log.amount.toStringAsFixed(2)}',
      status: isSettlement ? 'Settled' : 'Total',
    );
  }

  static String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
