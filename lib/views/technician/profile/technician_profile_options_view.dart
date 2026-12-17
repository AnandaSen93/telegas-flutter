import 'package:flutter/material.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_actions.dart';
import '../shared/technician_widgets.dart';

import '../../../shared/theme/app_design.dart';

class TechnicianProfileOptionsView extends StatelessWidget {
  const TechnicianProfileOptionsView({super.key});

  static const _options = [
    _ProfileOption(
      title: 'Notifications',
      description: 'Job and service updates',
      icon: Icons.notifications_none_outlined,
    ),
    _ProfileOption(
      title: 'Support',
      description: 'Get help from TeleGas',
      icon: Icons.support_agent_outlined,
    ),
    _ProfileOption(
      title: 'Settings',
      description: 'Manage account preferences and security',
      icon: Icons.settings_outlined,
    ),
    _ProfileOption(
      title: 'Privacy Policy',
      description: 'How TeleGas protects your personal information.',
      icon: Icons.verified_user_outlined,
    ),
    _ProfileOption(
      title: 'Terms and Condition',
      description: 'Review the terms and conditions of using TeleGas.',
      icon: Icons.article_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < _options.length; index++) ...[
          _ProfileOptionCard(
            option: _options[index],
            onTap: () => _openOption(context, _options[index]),
          ),
          if (index != _options.length - 1) const SizedBox(height: 12),
        ],
        const SizedBox(height: 14),
        _LogoutTile(onTap: () => _confirmLogout(context)),
      ],
    );
  }

  void _openOption(BuildContext context, _ProfileOption option) {
    if (option.title == 'Notifications') {
      TechnicianPageHeader.showNotifications(context);
      return;
    }

    if (option.title == 'Settings') {
      _showSettings(context);
      return;
    }

    _showMessage(context, '${option.title} is not connected yet.');
  }

  Future<void> _showSettings(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Settings',
                style: TextStyle(
                  fontFamily: AppTypography.headingFontFamily,
                  color: TechnicianColors.ink,
                  fontFamily: AppTypography.headingFontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Manage your sign-in security or review account options.',
                style: TextStyle(color: TechnicianColors.muted, fontSize: 14),
              ),
              const SizedBox(height: 18),
              const _SettingsTile(
                title: 'Change password',
                description: 'Update the password you use to sign in.',
                icon: Icons.lock_reset_outlined,
              ),
              const SizedBox(height: 10),
              const _SettingsTile(
                title: 'Delete account',
                description: 'Review the account deletion options.',
                icon: Icons.delete_outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Log out?',
          style: TextStyle(color: TechnicianColors.ink),
        ),
        content: const Text(
          'Are you sure you want to log out of your TeleGas account?',
          style: TextStyle(color: TechnicianColors.muted),
        ),
        actions: [
          TextButton(
            key: const Key('technician-profile-logout-no'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            key: const Key('technician-profile-logout-yes'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: TechnicianColors.blue,
            ),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (!context.mounted || shouldLogout != true) {
      return;
    }

    await logoutToLogin(context);
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ProfileOption {
  const _ProfileOption({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}

class _ProfileOptionCard extends StatelessWidget {
  const _ProfileOptionCard({required this.option, required this.onTap});

  final _ProfileOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key(
          'technician-profile-option-${option.title.toLowerCase().replaceAll(' ', '-')}',
        ),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 78,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: TechnicianColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(option.icon, color: TechnicianColors.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title,
                        style: const TextStyle(
                          color: TechnicianColors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        option.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: TechnicianColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: TechnicianColors.muted,
                  size: 23,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TechnicianColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: TechnicianColors.blue, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: TechnicianColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    color: TechnicianColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: TechnicianColors.muted),
        ],
      ),
    );
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: const Key('technician-profile-logout'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: TechnicianColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.logout, color: TechnicianColors.blue),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Logout',
                      style: TextStyle(
                        color: TechnicianColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'End your current session safely.',
                      style: TextStyle(
                        color: TechnicianColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: TechnicianColors.muted,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
