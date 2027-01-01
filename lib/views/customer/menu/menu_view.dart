import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../home/customer_home_view.dart';
import '../notifications/notification_list_view.dart';
import '../notifications/notification_provider.dart';
import '../others/others_view.dart';
import '../profile/customer_profile_view.dart';
import '../profile/customer_profile_provider.dart';
import '../services/customer_services_view.dart';
import 'menu_provider.dart';

class MenuView extends StatelessWidget {
  const MenuView({super.key});

  static const _tabs = [
    _MenuTab(label: 'Home', iconAsset: 'assets/images/menu_home.png'),
    _MenuTab(label: 'Services', iconAsset: 'assets/images/menu_service.png'),
    _MenuTab(label: 'Profile', iconAsset: 'assets/images/menu_profile.png'),
    _MenuTab(label: 'Others', iconAsset: 'assets/images/menu_others.png'),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MenuProvider>();
    final unreadCount = context.watch<NotificationProvider>().unreadCount;
    final authSession = context.watch<AuthSessionProvider>();
    final profile = context.watch<CustomerProfileProvider>();
    final userName = profile.name.isEmpty
        ? authSession.user?.name
        : profile.name;

    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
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
              bottom: false,
              child: Column(
                children: [
                  if (provider.selectedIndex == 0)
                    _HomeHeader(
                      unreadCount: unreadCount,
                      userName: userName,
                      avatarUrl: profile.avatarUrl,
                    ),
                  Expanded(
                    child: _buildSelectedContent(provider.selectedIndex),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: ColoredBox(
            color: AppColors.navy,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 62,

                child: Row(
                  children: List.generate(_tabs.length, (index) {
                    final tab = _tabs[index];
                    final isSelected = index == provider.selectedIndex;
                    final color = isSelected
                        ? AppColors.accent
                        : AppColors.textMuted;

                    return Expanded(
                      child: InkWell(
                        key: Key('menu-tab-$index'),
                        onTap: () =>
                            context.read<MenuProvider>().selectTab(index),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ImageIcon(
                              AssetImage(tab.iconAsset),
                              color: color,
                              size: 23,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              tab.label,
                              style: TextStyle(
                                color: color,
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedContent(int index) {
    switch (index) {
      case 0:
        // TODO: Load the customer Home view here as the initial page.
        return const CustomerHomeView();
      case 1:
        return const CustomerServicesView();
      case 2:
        return const CustomerProfileView();
      case 3:
        return const OthersView();
      default:
        return const SizedBox.expand();
    }
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.unreadCount,
    required this.userName,
    required this.avatarUrl,
  });

  final int unreadCount;
  final String? userName;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final displayName = userName?.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 16, 0),
      child: Row(
        children: [
          AppProfileAvatar(
            name: displayName,
            imageUrl: avatarUrl,
            radius: 25,
            backgroundColor: AppColors.textMuted,
            foregroundColor: AppColors.mediumBlue,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formattedDate(DateTime.now()),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayName == null || displayName.isEmpty
                      ? 'Welcome'
                      : 'Good Morning, $displayName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.white,
                    fontFamily: AppTypography.headingFontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.navy.withValues(alpha: 0.55),
                child: IconButton(
                  tooltip: 'Notifications',
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationListView(),
                    ),
                  ),
                  icon: const Icon(
                    Icons.notifications_none,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 17,
                      minHeight: 17,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE4483D),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formattedDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final day = date.day;
    final suffix = day % 100 >= 11 && day % 100 <= 13
        ? 'th'
        : switch (day % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };

    return '${weekdays[date.weekday - 1]}, $day$suffix '
        '${months[date.month - 1]}, ${date.year}';
  }
}

class _MenuTab {
  const _MenuTab({required this.label, required this.iconAsset});

  final String label;
  final String iconAsset;
}
