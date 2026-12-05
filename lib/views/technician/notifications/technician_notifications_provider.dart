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
  final List<TechnicianNotification> _notifications = [
    const TechnicianNotification(
      id: 'new-job',
      title: 'New job assigned',
      message: 'Ama Mensah · Refill delivery',
      timeLabel: '12 minutes ago',
      icon: Icons.assignment_add,
      isRead: false,
    ),
    const TechnicianNotification(
      id: 'job-accepted',
      title: 'Job accepted',
      message: 'Kwame Boateng · Meter inspection',
      timeLabel: '45 minutes ago',
      icon: Icons.task_alt_outlined,
      isRead: false,
    ),
    const TechnicianNotification(
      id: 'job-on-the-way',
      title: 'Work in progress',
      message: 'You are on the way to Akosua Frimpong.',
      timeLabel: '1 hour ago',
      icon: Icons.directions_car_outlined,
      isRead: false,
    ),
    const TechnicianNotification(
      id: 'job-completed',
      title: 'Job completed',
      message: 'Your service for Kojo Antwi was recorded.',
      timeLabel: 'Yesterday',
      icon: Icons.check_circle_outline,
      isRead: true,
    ),
    const TechnicianNotification(
      id: 'account-update',
      title: 'Account update',
      message: 'Your technician profile is up to date.',
      timeLabel: '2 days ago',
      icon: Icons.person_outline,
      isRead: true,
    ),
  ];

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
