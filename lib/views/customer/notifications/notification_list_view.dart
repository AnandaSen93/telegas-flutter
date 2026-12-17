import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../../shared/widgets/app_back_button.dart';
import 'notification_provider.dart';

class NotificationListView extends StatelessWidget {
  const NotificationListView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final notifications = provider.filteredNotifications;

    return Scaffold(
      backgroundColor: AppColors.blue,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.mediumBlue, AppColors.blue],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
                child: Row(
                  children: [
                    AppBackButton(
                      key: const Key('notifications-back'),
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        '  Notifications',
                        style: TextStyle(
                          fontFamily: AppTypography.headingFontFamily,
                          color: AppColors.white,
                          fontFamily: AppTypography.headingFontFamily,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (provider.unreadCount > 0)
                      TextButton(
                        key: const Key('notifications-mark-all-read'),
                        onPressed: provider.markAllRead,
                        child: const Text(
                          'Mark all read',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 0, 18, 14),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Stay updated with your account activity.',
                    style: AppTypography.description,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    for (final filter in NotificationFilter.values)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: filter == NotificationFilter.values.last
                                ? 0
                                : 8,
                          ),
                          child: _FilterButton(
                            filter: filter,
                            selected: provider.filter == filter,
                            unreadCount: provider.unreadCount,
                            onTap: () => provider.setFilter(filter),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: notifications.isEmpty
                    ? const _EmptyNotifications()
                    : ListView.separated(
                        key: const Key('notification-list'),
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                        itemCount: notifications.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => _NotificationTile(
                          notification: notifications[index],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.filter,
    required this.selected,
    required this.unreadCount,
    required this.onTap,
  });

  final NotificationFilter filter;
  final bool selected;
  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = switch (filter) {
      NotificationFilter.all => 'All',
      NotificationFilter.unread => 'Unread ($unreadCount)',
      NotificationFilter.read => 'Read',
    };

    return Material(
      color: selected
          ? AppColors.accent
          : AppColors.navy.withValues(alpha: 0.5),
      child: InkWell(
        key: Key('notification-filter-${filter.name}'),
        onTap: onTap,
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.textMuted,
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<NotificationProvider>();

    return Material(
      color: AppColors.mediumBlue.withValues(alpha: 0.9),
      child: InkWell(
        key: Key('notification-item-${notification.id}'),
        onTap: () => provider.toggleRead(notification.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                color: AppColors.white,
                child: Icon(
                  notification.icon,
                  color: AppColors.brightBlue,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 15,
                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            key: Key('notification-unread-${notification.id}'),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      notification.message,
                      style: AppTypography.cardDescription,
                    ),
                    const SizedBox(height: 7),
                    Text(
                      notification.timeLabel,
                      style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<bool>(
                key: Key('notification-actions-${notification.id}'),
                tooltip: 'Notification options',
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                color: AppColors.navy,
                onSelected: (isRead) =>
                    provider.setRead(notification.id, isRead),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: !notification.isRead,
                    child: Text(
                      notification.isRead ? 'Mark as unread' : 'Mark as read',
                      style: const TextStyle(color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.notifications_none,
              color: AppColors.textMuted,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text('No notifications', style: AppTypography.cardTitle),
            const SizedBox(height: 5),
            Text(
              'You’re all caught up in this category.',
              textAlign: TextAlign.center,
              style: AppTypography.cardDescription,
            ),
          ],
        ),
      ),
    );
  }
}
