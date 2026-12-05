class ReferralAffiliateHomeProvider {
  const ReferralAffiliateHomeProvider();

  static const totalReferrals = 268;
  static const conversions = 198;
  static const availableBalance = 'GH¢ 12,480.00';
  static const pendingBalance = 'GH¢ 3,240';
  static const referralCode = 'TG-MERIDIAN-104';

  String get conversionRate =>
      (conversions / totalReferrals * 100).toStringAsFixed(1);

  List<ReferralAffiliateRecord> get recentReferrals => const [
    ReferralAffiliateRecord(
      initials: 'AF',
      name: 'Akosua Frimpong',
      reference: 'TG-CUS-1003',
      status: ReferralStatus.inProgress,
      amount: 'GH¢ 180.00',
    ),
    ReferralAffiliateRecord(
      initials: 'YO',
      name: 'Yaw Owusu',
      reference: 'New Registration',
      status: ReferralStatus.pending,
    ),
    ReferralAffiliateRecord(
      initials: 'AK',
      name: 'Abena Koomson',
      reference: 'TG-CUS-1010',
      status: ReferralStatus.inProgress,
      amount: 'GH¢ 210.00',
    ),
    ReferralAffiliateRecord(
      initials: 'KB',
      name: 'Kwame Boateng',
      reference: 'TG-CUS-1015',
      status: ReferralStatus.inProgress,
      amount: 'GH¢ 200.00',
    ),
  ];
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
