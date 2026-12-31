import 'package:flutter/foundation.dart';

import 'referral_affiliate_earnings_api.dart';

enum AffiliateEarningsFilter { all, commissions, settlements }

enum AffiliateEarningType { commission, settlement }

class ReferralAffiliateEarningsProvider extends ChangeNotifier {
  AffiliateEarningsFilter _selectedFilter = AffiliateEarningsFilter.all;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;
  AffiliateEarningsResponse? _response;
  int _loadGeneration = 0;

  AffiliateEarningsFilter get selectedFilter => _selectedFilter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AffiliateEarningsResponse? get response => _response;
  String get totalCommission =>
      'GH¢ ${(_response?.totalCommission ?? 0).toStringAsFixed(2)}';
  String get pendingSettlement =>
      'GH¢ ${(_response?.pendingSettlement ?? 0).toStringAsFixed(2)}';

  Future<void> loadEarnings(
    ReferralAffiliateEarningsApi api, {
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

  List<ReferralAffiliateEarning> get visibleEarnings {
    final query = _searchQuery.trim().toLowerCase();

    final earnings =
        _response?.logs.map(_mapLog).toList(growable: false) ??
        const <ReferralAffiliateEarning>[];

    return earnings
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

  static ReferralAffiliateEarning _mapLog(AffiliateEarningLog log) {
    final isSettlement = log.logType.toUpperCase() == 'SETTLEMENT';
    return ReferralAffiliateEarning(
      type: isSettlement
          ? AffiliateEarningType.settlement
          : AffiliateEarningType.commission,
      title: isSettlement ? 'Affiliate settlement' : log.customerName,
      customerReference: isSettlement ? null : 'TG-CUS-${log.customerId}',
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
