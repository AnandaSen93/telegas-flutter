import 'package:flutter/material.dart';

enum EstateNotificationFilter { all, unread, read }

class EstatePartnerNotification {
  const EstatePartnerNotification({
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

  EstatePartnerNotification copyWith({bool? isRead}) =>
      EstatePartnerNotification(
        id: id,
        title: title,
        message: message,
        timeLabel: timeLabel,
        icon: icon,
        isRead: isRead ?? this.isRead,
      );
}

class EstatePartnerNotificationsProvider extends ChangeNotifier {
  final List<EstatePartnerNotification> _notifications = [
    const EstatePartnerNotification(
      id: 'unit-connection',
      title: 'Estate connection completed',
      message: 'Gas service is now connected at Estate B14.',
      timeLabel: '1 hour ago',
      icon: Icons.local_fire_department_outlined,
      isRead: false,
    ),
    const EstatePartnerNotification(
      id: 'new-customer',
      title: 'New customer added',
      message: 'Ama Mensah was added to Estate B14.',
      timeLabel: 'Today, 9:15 AM',
      icon: Icons.person_add_alt_1_outlined,
      isRead: false,
    ),
    const EstatePartnerNotification(
      id: 'installation-scheduled',
      title: 'Installation scheduled',
      message: 'A gas connection visit is scheduled for Estate D22.',
      timeLabel: 'Yesterday',
      icon: Icons.event_available_outlined,
      isRead: false,
    ),
    const EstatePartnerNotification(
      id: 'commission-update',
      title: 'Commission update',
      message: 'Your latest estate commission summary is ready.',
      timeLabel: '2 days ago',
      icon: Icons.account_balance_wallet_outlined,
      isRead: true,
    ),
    const EstatePartnerNotification(
      id: 'unit-review',
      title: 'Estate review reminder',
      message: 'Review vacant and pending estates in your estate.',
      timeLabel: '4 days ago',
      icon: Icons.apartment_outlined,
      isRead: true,
    ),
  ];

  EstateNotificationFilter _filter = EstateNotificationFilter.all;

  EstateNotificationFilter get filter => _filter;
  int get unreadCount => _notifications.where((item) => !item.isRead).length;
  List<EstatePartnerNotification> get notifications =>
      List.unmodifiable(_notifications);

  List<EstatePartnerNotification> get filteredNotifications =>
      switch (_filter) {
        EstateNotificationFilter.all => notifications,
        EstateNotificationFilter.unread =>
          notifications.where((item) => !item.isRead).toList(),
        EstateNotificationFilter.read =>
          notifications.where((item) => item.isRead).toList(),
      };

  void setFilter(EstateNotificationFilter filter) {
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
