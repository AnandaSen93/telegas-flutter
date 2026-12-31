import 'package:flutter/material.dart';

enum DistributorNotificationFilter { all, unread, read }

class DistributorNotification {
  const DistributorNotification({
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

  DistributorNotification copyWith({bool? isRead}) => DistributorNotification(
    id: id,
    title: title,
    message: message,
    timeLabel: timeLabel,
    icon: icon,
    isRead: isRead ?? this.isRead,
  );
}

class DistributorNotificationsProvider extends ChangeNotifier {
  final List<DistributorNotification> _notifications = [];

  DistributorNotificationFilter _filter = DistributorNotificationFilter.all;

  DistributorNotificationFilter get filter => _filter;
  int get unreadCount => _notifications.where((item) => !item.isRead).length;
  List<DistributorNotification> get notifications =>
      List.unmodifiable(_notifications);

  List<DistributorNotification> get filteredNotifications => switch (_filter) {
    DistributorNotificationFilter.all => notifications,
    DistributorNotificationFilter.unread =>
      notifications.where((item) => !item.isRead).toList(),
    DistributorNotificationFilter.read =>
      notifications.where((item) => item.isRead).toList(),
  };

  void setFilter(DistributorNotificationFilter filter) {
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

    _notifications[index] = _notifications[index].copyWith(
      isRead: !_notifications[index].isRead,
    );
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
