import 'package:flutter/material.dart';

enum TechnicianNotificationFilter { all, unread, read }

class TechnicianNotification {
  const TechnicianNotification({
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

  TechnicianNotification copyWith({bool? isRead}) => TechnicianNotification(
    id: id,
    title: title,
    message: message,
    timeLabel: timeLabel,
    icon: icon,
    isRead: isRead ?? this.isRead,
  );
}

class TechnicianNotificationsProvider extends ChangeNotifier {
  final List<TechnicianNotification> _notifications = [];

  TechnicianNotificationFilter _filter = TechnicianNotificationFilter.all;

  TechnicianNotificationFilter get filter => _filter;
  int get unreadCount => _notifications.where((item) => !item.isRead).length;
  List<TechnicianNotification> get notifications =>
      List.unmodifiable(_notifications);

  List<TechnicianNotification> get filteredNotifications => switch (_filter) {
    TechnicianNotificationFilter.all => notifications,
    TechnicianNotificationFilter.unread =>
      notifications.where((item) => !item.isRead).toList(),
    TechnicianNotificationFilter.read =>
      notifications.where((item) => item.isRead).toList(),
  };

  void setFilter(TechnicianNotificationFilter filter) {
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
