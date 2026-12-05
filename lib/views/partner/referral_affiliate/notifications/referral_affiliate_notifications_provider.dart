import 'package:flutter/material.dart';

enum AffiliateNotificationFilter { all, unread, read }

class AffiliateNotification {
  const AffiliateNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.icon,
    required this.isRead,
  });

  final String id;
  final String title;
  final String message;
  final String timeLabel;
  final IconData icon;
  final bool isRead;

  AffiliateNotification copyWith({bool? isRead}) => AffiliateNotification(
    id: id,
    title: title,
    message: message,
    timeLabel: timeLabel,
    icon: icon,
    isRead: isRead ?? this.isRead,
  );
}

class ReferralAffiliateNotificationsProvider extends ChangeNotifier {
  final List<AffiliateNotification> _notifications = [
    const AffiliateNotification(
      id: 'referral-converted',
      title: 'Referral converted',
      message: 'A new customer joined TeleGas using your referral code.',
      timeLabel: '2 hours ago',
      icon: Icons.person_add_alt_1_outlined,
      isRead: false,
    ),
    const AffiliateNotification(
      id: 'commission-total',
      title: 'Commission is total',
      message: 'Your GH¢ 180.00 commission for Estate B14 is ready.',
      timeLabel: 'Yesterday',
      icon: Icons.account_balance_wallet_outlined,
      isRead: false,
    ),
    const AffiliateNotification(
      id: 'settlement-update',
      title: 'Settlement update',
      message: 'Your pending settlement is being reviewed.',
      timeLabel: '2 days ago',
      icon: Icons.receipt_long_outlined,
      isRead: false,
    ),
    const AffiliateNotification(
      id: 'referral-received',
      title: 'New referral received',
      message: 'Someone signed up with your affiliate referral code.',
      timeLabel: '4 days ago',
      icon: Icons.link_outlined,
      isRead: true,
    ),
    const AffiliateNotification(
      id: 'weekly-summary',
      title: 'Your referral summary is ready',
      message: 'Review your latest referrals and commission activity.',
      timeLabel: '1 week ago',
      icon: Icons.insights_outlined,
      isRead: true,
    ),
  ];

  AffiliateNotificationFilter _filter = AffiliateNotificationFilter.all;

  AffiliateNotificationFilter get filter => _filter;
  int get unreadCount => _notifications.where((item) => !item.isRead).length;
  List<AffiliateNotification> get notifications =>
      List.unmodifiable(_notifications);

  List<AffiliateNotification> get filteredNotifications => switch (_filter) {
    AffiliateNotificationFilter.all => notifications,
    AffiliateNotificationFilter.unread =>
      notifications.where((item) => !item.isRead).toList(),
    AffiliateNotificationFilter.read =>
      notifications.where((item) => item.isRead).toList(),
  };

  void setFilter(AffiliateNotificationFilter filter) {
    if (_filter == filter) {
      return;
    }

    _filter = filter;
    notifyListeners();
  }

  void toggleRead(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }

    final notification = _notifications[index];
    _notifications[index] = notification.copyWith(isRead: !notification.isRead);
    notifyListeners();
  }

  void setRead(String id, bool isRead) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1 || _notifications[index].isRead == isRead) {
      return;
    }

    _notifications[index] = _notifications[index].copyWith(isRead: isRead);
    notifyListeners();
  }

  void markAllRead() {
    if (unreadCount == 0) {
      return;
    }

    for (var index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
    notifyListeners();
  }
}
