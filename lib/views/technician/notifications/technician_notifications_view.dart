import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../shared/technician_widgets.dart';
import 'technician_notifications_provider.dart';

import '../../../shared/theme/app_design.dart';

class TechnicianNotificationsView extends StatelessWidget {
  const TechnicianNotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TechnicianNotificationsProvider>();
    final notifications = provider.filteredNotifications;

    return Scaffold(
      key: const Key('technician-notifications-page'),
      backgroundColor: TechnicianColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('technician-notifications-back'),
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: TechnicianColors.ink,
                      size: 19,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        fontFamily: AppTypography.headingFontFamily,
                        color: TechnicianColors.ink,
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (provider.unreadCount > 0)
                    TextButton(
                      key: const Key('technician-notifications-mark-all-read'),
                      onPressed: provider.markAllRead,
                      child: const Text(
                        'Mark all read',
                        style: TextStyle(
                          color: TechnicianColors.blue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  provider.unreadCount == 0
                      ? 'You’re all caught up on technician updates.'
                      : 'You have ${provider.unreadCount} unread updates '
                            'about jobs and services.',
                  style: const TextStyle(
                    color: TechnicianColors.muted,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  for (final filter in TechnicianNotificationFilter.values)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: filter == TechnicianNotificationFilter.read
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
            const SizedBox(height: 14),
            Expanded(
              child: notifications.isEmpty
                  ? const _EmptyNotifications()
                  : ListView.separated(
                      key: const Key('technician-notification-list'),
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                      itemCount: notifications.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          _NotificationTile(notification: notifications[index]),
                    ),
            ),
          ],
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

  final TechnicianNotificationFilter filter;
  final bool selected;
  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = switch (filter) {
      TechnicianNotificationFilter.all => 'All',
      TechnicianNotificationFilter.unread => 'Unread ($unreadCount)',
      TechnicianNotificationFilter.read => 'Read',
    };

    return Material(
      color: selected ? TechnicianColors.blue : Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        key: Key('technician-notification-filter-${filter.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? TechnicianColors.blue : const Color(0xFFD8E3EC),
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : TechnicianColors.ink,
              fontSize: 12,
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

  final TechnicianNotification notification;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TechnicianNotificationsProvider>();

    return Material(
      color: notification.isRead ? Colors.white : const Color(0xFFDCEFFA),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('technician-notification-item-${notification.id}'),
        onTap: () => provider.toggleRead(notification.id),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: TechnicianColors.blue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  notification.icon,
                  color: TechnicianColors.blue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 11),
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
                              color: TechnicianColors.ink,
                              fontSize: 14,
                              fontWeight: notification.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            key: Key(
                              'technician-notification-unread-${notification.id}',
                            ),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: TechnicianColors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: const TextStyle(
                        color: TechnicianColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.timeLabel,
                      style: const TextStyle(
                        color: TechnicianColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<bool>(
                key: Key('technician-notification-actions-${notification.id}'),
                tooltip: 'Notification options',
                icon: const Icon(
                  Icons.more_vert,
                  color: TechnicianColors.muted,
                  size: 19,
                ),
                onSelected: (isRead) =>
                    provider.setRead(notification.id, isRead),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: !notification.isRead,
                    child: Text(
                      notification.isRead ? 'Mark as unread' : 'Mark as read',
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
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none,
              color: TechnicianColors.blue,
              size: 46,
            ),
            SizedBox(height: 12),
            Text(
              'No notifications',
              style: TextStyle(
                color: TechnicianColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'You’re all caught up in this category.',
              textAlign: TextAlign.center,
              style: TextStyle(color: TechnicianColors.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
