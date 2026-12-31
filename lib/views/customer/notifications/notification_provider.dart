import 'package:flutter/material.dart';

enum NotificationFilter { all, unread, read }

class AppNotification {
  const AppNotification({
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

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    title: title,
    message: message,
    timeLabel: timeLabel,
    icon: icon,
    isRead: isRead ?? this.isRead,
  );
}

class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = [];

  NotificationFilter _filter = NotificationFilter.all;

  NotificationFilter get filter => _filter;
  int get unreadCount => _notifications.where((item) => !item.isRead).length;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  List<AppNotification> get filteredNotifications => switch (_filter) {
    NotificationFilter.all => notifications,
    NotificationFilter.unread =>
      notifications.where((item) => !item.isRead).toList(),
    NotificationFilter.read =>
      notifications.where((item) => item.isRead).toList(),
  };

  void clearSessionData() {
    _filter = NotificationFilter.all;
    _notifications.clear();
    notifyListeners();
  }

  void setFilter(NotificationFilter filter) {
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

    final item = _notifications[index];
    _notifications[index] = item.copyWith(isRead: !item.isRead);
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
