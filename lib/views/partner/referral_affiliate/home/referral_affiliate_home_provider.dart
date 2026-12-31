import 'package:flutter/foundation.dart';

import 'referral_affiliate_home_api.dart';

class ReferralAffiliateHomeProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  ReferralAffiliateHomepage? _homepage;
  int _loadGeneration = 0;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  ReferralAffiliateHomepage? get homepage => _homepage;

  Future<void> loadHomepage(
    ReferralAffiliateHomeApi api, {
    required String? accessToken,
    bool forceReload = false,
  }) async {
    if (_isLoading || (!forceReload && _hasLoaded)) return;
    if (accessToken == null || accessToken.trim().isEmpty) {
      _error = 'Your login session has expired. Please sign in again.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    final generation = ++_loadGeneration;
    notifyListeners();
    try {
      _homepage = await api.getHomepage(accessToken: accessToken);
      if (generation == _loadGeneration) _hasLoaded = true;
    } on Exception catch (error) {
      if (generation == _loadGeneration) _error = error.toString();
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  List<ReferralAffiliateRecord> get recentReferrals {
    final customers = _homepage?.recentReferralCustomers ?? const [];
    return customers
        .map(
          (customer) => ReferralAffiliateRecord(
            initials: _initials(customer.name),
            name: customer.name,
            reference: customer.email,
            status: customer.status.toUpperCase() == 'PENDING_VERIFICATION'
                ? ReferralStatus.pending
                : ReferralStatus.inProgress,
            amount: customer.totalEarning > 0
                ? 'GH¢ ${customer.totalEarning.toStringAsFixed(2)}'
                : null,
          ),
        )
        .toList(growable: false);
  }

  String get referralCode => _homepage?.referralCode ?? '';
  int get totalReferrals => _homepage?.totalReferralCustomerCount ?? 0;
  String get availableBalance =>
      'GH¢ ${(_homepage?.totalEarningAmount ?? 0).toStringAsFixed(2)}';

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    if (parts.isEmpty) return '?';
    final initials = parts.take(2).map((part) => part[0].toUpperCase()).join();
    return initials;
  }
}

class ReferralAffiliateRecord {
  const ReferralAffiliateRecord({
    required this.initials,
    required this.name,
    required this.reference,
    required this.status,
    this.amount,
  });

  final String initials;
  final String name;
  final String reference;
  final ReferralStatus status;
  final String? amount;
}

enum ReferralStatus { inProgress, pending }
