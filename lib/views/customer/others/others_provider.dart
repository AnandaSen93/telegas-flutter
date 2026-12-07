import 'package:flutter/material.dart';

class OthersProvider {
  const OthersProvider();

  List<OthersMenuItem> get items => const [
    OthersMenuItem(
      title: 'Notifications',
      description: 'Alerts, orders and billing',
      icon: Icons.notifications_none_outlined,
    ),
    OthersMenuItem(
      title: 'Support',
      description: 'Get help from TeleGas',
      icon: Icons.support_agent_outlined,
      imageAsset: 'assets/images/support.png',
    ),
    OthersMenuItem(
      title: 'Settings',
      description: 'Manage account preferences and security',
      icon: Icons.settings_outlined,
    ),
    OthersMenuItem(
      title: 'Privacy Policy',
      description: 'How TeleGas protects your personal information.',
      icon: Icons.verified_user_outlined,
    ),
    OthersMenuItem(
      title: 'Terms and Condition',
      description: 'Review the terms and conditions of using TeleGas.',
      icon: Icons.article_outlined,
    ),
  ];
}

class OthersMenuItem {
  const OthersMenuItem({
    required this.title,
    required this.description,
    required this.icon,
    this.imageAsset,
  });

  final String title;
  final String description;
  final IconData icon;
  final String? imageAsset;
}
