import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import 'referral_affiliate_notifications_provider.dart';

import '../../../../shared/theme/app_design.dart';

const _background = Color(0xFFF0F6FC);
const _blue = Color(0xFF0690D1);
const _ink = Color(0xFF1F3448);
const _muted = Color(0xFF78899A);

class ReferralAffiliateNotificationsView extends StatelessWidget {
  const ReferralAffiliateNotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReferralAffiliateNotificationsProvider>();
    final notifications = provider.filteredNotifications;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('affiliate-notifications-back'),
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: _ink,
                      size: 19,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        fontFamily: AppTypography.headingFontFamily,
                        color: _ink,
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (provider.unreadCount > 0)
                    TextButton(
                      key: const Key('affiliate-notifications-mark-all-read'),
                      onPressed: provider.markAllRead,
                      child: const Text(
                        'Mark all read',
                        style: TextStyle(
                          color: _blue,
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
                      ? 'You’re all caught up on referral activity.'
                      : 'You have ${provider.unreadCount} unread updates '
                            'about referrals and earnings.',
                  style: const TextStyle(color: _muted, fontSize: 13),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  for (final filter in AffiliateNotificationFilter.values)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right:
                              filter == AffiliateNotificationFilter.values.last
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
                      key: const Key('affiliate-notification-list'),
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

  final AffiliateNotificationFilter filter;
  final bool selected;
  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = switch (filter) {
      AffiliateNotificationFilter.all => 'All',
      AffiliateNotificationFilter.unread => 'Unread ($unreadCount)',
      AffiliateNotificationFilter.read => 'Read',
    };

    return Material(
      color: selected ? _blue : Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        key: Key('affiliate-notification-filter-${filter.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? _blue : const Color(0xFFDCE8F1),
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _ink,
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

  final AffiliateNotification notification;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ReferralAffiliateNotificationsProvider>();

    return Material(
      color: notification.isRead ? Colors.white : const Color(0xFFE7F3FA),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('affiliate-notification-item-${notification.id}'),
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
                  color: _blue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(notification.icon, color: _blue, size: 22),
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
                              color: _ink,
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
                              'affiliate-notification-unread-${notification.id}',
                            ),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: _blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.timeLabel,
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<bool>(
                key: Key('affiliate-notification-actions-${notification.id}'),
                tooltip: 'Notification options',
                icon: const Icon(Icons.more_vert, color: _muted, size: 19),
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
            Icon(Icons.notifications_none, color: _muted, size: 46),
            SizedBox(height: 12),
            Text(
              'No notifications',
              style: TextStyle(
                color: _ink,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'You’re all caught up in this category.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
