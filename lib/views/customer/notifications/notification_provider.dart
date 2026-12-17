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
  static const _initialNotifications = <AppNotification>[
    const AppNotification(
      id: 'low-gas',
      title: 'Low gas alert',
      message: 'Your gas level is getting low. Plan a refill soon.',
      timeLabel: '2 hours ago',
      icon: Icons.local_fire_department_outlined,
      isRead: false,
    ),
    const AppNotification(
      id: 'order-delivered',
      title: 'Order delivered',
      message: 'Your order TG-ORD-1001 has been delivered.',
      timeLabel: 'Yesterday',
      icon: Icons.local_shipping_outlined,
      isRead: false,
    ),
    const AppNotification(
      id: 'payment-received',
      title: 'Payment received',
      message: 'Your recent TeleGas payment was received.',
      timeLabel: '2 days ago',
      icon: Icons.receipt_long_outlined,
      isRead: false,
    ),
    const AppNotification(
      id: 'service-scheduled',
      title: 'Service scheduled',
      message: 'A technician visit has been scheduled for your account.',
      timeLabel: '4 days ago',
      icon: Icons.event_available_outlined,
      isRead: true,
    ),
    const AppNotification(
      id: 'welcome',
      title: 'Welcome to TeleGas',
      message: 'Manage your gas and water services from one place.',
      timeLabel: '1 week ago',
      icon: Icons.waving_hand_outlined,
      isRead: true,
    ),
  ];
  final List<AppNotification> _notifications = List.of(_initialNotifications);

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
    _notifications
      ..clear()
      ..addAll(_initialNotifications);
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
