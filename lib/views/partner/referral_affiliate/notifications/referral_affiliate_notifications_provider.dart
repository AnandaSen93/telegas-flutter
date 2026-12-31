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
  final List<AffiliateNotification> _notifications = [];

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
