import 'package:flutter/material.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_actions.dart';
import '../../../shared/auth/change_password_request.dart';

class ReferralAffiliateProfileOptionsView extends StatelessWidget {
  const ReferralAffiliateProfileOptionsView({super.key});

  static const _options = [
    _ProfileOption(
      title: 'Notifications',
      description: 'Alerts, orders and billing',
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
          _AffiliateOptionCard(
            option: _options[index],
            onTap: () => _openOption(context, _options[index]),
          ),
          if (index != _options.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  void _openOption(BuildContext context, _ProfileOption option) {
    switch (option.title) {
      case 'Notifications':
        _showMessage(context, 'Affiliate notifications are not connected yet.');
        return;
      case 'Settings':
        _showSettings(context);
        return;
      default:
        _showMessage(context, '${option.title} is not connected yet.');
    }
  }

  Future<void> _showSettings(BuildContext context) async {
    final action = await showModalBottomSheet<_AffiliateSettingsAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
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
                  color: Color(0xFF1F3448),
                  fontFamily: AppTypography.headingFontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Manage your sign-in security or review account options.',
                style: TextStyle(color: Color(0xFF78899A), fontSize: 14),
              ),
              const SizedBox(height: 18),
              _AffiliateSettingsTile(
                key: const Key('affiliate-profile-settings-change-password'),
                title: 'Change password',
                description: 'Update the password you use to sign in.',
                icon: Icons.lock_reset_outlined,
                onTap: () => Navigator.of(
                  sheetContext,
                ).pop(_AffiliateSettingsAction.changePassword),
              ),
              const SizedBox(height: 10),
              _AffiliateSettingsTile(
                key: const Key('affiliate-profile-settings-delete-account'),
                title: 'Delete account',
                description: 'Review the account deletion options.',
                icon: Icons.delete_outline,
                onTap: () => Navigator.of(
                  sheetContext,
                ).pop(_AffiliateSettingsAction.deleteAccount),
              ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }

    if (action == _AffiliateSettingsAction.changePassword) {
      final message = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        showDragHandle: true,
        builder: (_) => const _ChangeAffiliatePasswordSheet(),
      );
      if (context.mounted && message != null) {
        _showMessage(context, message);
      }
      return;
    }

    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('affiliate-profile-delete-account-dialog'),
        backgroundColor: Colors.white,
        title: const Text(
          'Delete account?',
          style: TextStyle(
            fontFamily: AppTypography.headingFontFamily,
            color: Color(0xFF1F3448),
            fontFamily: AppTypography.headingFontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'Account deletion is not connected yet. Choosing Yes will return '
          'you to Login; your account and data will not be deleted.',
          style: TextStyle(color: Color(0xFF78899A)),
        ),
        actions: [
          TextButton(
            key: const Key('affiliate-profile-delete-account-no'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            key: const Key('affiliate-profile-delete-account-yes'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0690D1),
            ),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (!context.mounted || shouldContinue != true) {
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

enum _AffiliateSettingsAction { changePassword, deleteAccount }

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

class _AffiliateOptionCard extends StatelessWidget {
  const _AffiliateOptionCard({required this.option, required this.onTap});

  final _ProfileOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key(
          'affiliate-profile-option-${option.title.toLowerCase().replaceAll(' ', '-')}',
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
                    color: const Color(0xFFEAF4FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    option.icon,
                    color: const Color(0xFF0690D1),
                    size: 22,
                  ),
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
                          color: Color(0xFF1F3448),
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
                          color: Color(0xFF78899A),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF78899A),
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

class _AffiliateSettingsTile extends StatelessWidget {
  const _AffiliateSettingsTile({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF0F6FC),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF0690D1), size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF1F3448),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF78899A),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF78899A),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangeAffiliatePasswordSheet extends StatefulWidget {
  const _ChangeAffiliatePasswordSheet();

  @override
  State<_ChangeAffiliatePasswordSheet> createState() =>
      _ChangeAffiliatePasswordSheetState();
}

class _ChangeAffiliatePasswordSheetState
    extends State<_ChangeAffiliatePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateOldPassword(String? value) =>
      value == null || value.isEmpty ? 'Enter your old password' : null;

  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter a new password';
    }
    if (value.length < 8) {
      return 'Use at least 8 characters';
    }
    if (value == _oldPasswordController.text) {
      return 'Choose a password different from your old one';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirm your new password';
    }
    if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final message = await submitPasswordChange(
        context,
        currentPassword: _oldPasswordController.text,
        newPassword: _newPasswordController.text,
        confirmPassword: _confirmPasswordController.text,
      );
      if (mounted) Navigator.of(context).pop(message);
    } on Exception catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Change password',
                style: TextStyle(
                  fontFamily: AppTypography.headingFontFamily,
                  color: Color(0xFF1F3448),
                  fontFamily: AppTypography.headingFontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter your current password, then choose and confirm a new '
                'one.',
                style: TextStyle(color: Color(0xFF78899A), fontSize: 14),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
              const SizedBox(height: 18),
              _passwordField(
                key: const Key('affiliate-profile-old-password'),
                label: 'Old password',
                controller: _oldPasswordController,
                validator: _validateOldPassword,
              ),
              const SizedBox(height: 12),
              _passwordField(
                key: const Key('affiliate-profile-new-password'),
                label: 'New password',
                controller: _newPasswordController,
                validator: _validateNewPassword,
              ),
              const SizedBox(height: 12),
              _passwordField(
                key: const Key('affiliate-profile-confirm-password'),
                label: 'Confirm new password',
                controller: _confirmPasswordController,
                validator: _validateConfirmation,
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const Key('affiliate-profile-change-password-submit'),
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0690D1),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Submit'),
              ),
              TextButton(
                onPressed: _isSubmitting
                    ? null
                    : () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Color(0xFF78899A)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _passwordField({
    required Key key,
    required String label,
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      style: const TextStyle(color: Color(0xFF1F3448)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF78899A)),
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF0690D1)),
        filled: true,
        fillColor: const Color(0xFFF0F6FC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: validator,
    );
  }
}
