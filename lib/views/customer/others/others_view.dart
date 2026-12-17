import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/auth/auth_session_actions.dart';
import '../../shared/auth/change_password_request.dart';
import '../../../shared/theme/app_design.dart';
import '../notifications/notification_list_view.dart';
import 'others_provider.dart';

class OthersView extends StatelessWidget {
  const OthersView({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<OthersProvider>().items;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Others',
                style: TextStyle(
                  fontFamily: AppTypography.headingFontFamily,
                  color: AppColors.white,
                  fontFamily: AppTypography.headingFontFamily,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Everything you need to manage your TeleGas experience',
                style: AppTypography.description,
              ),
              const SizedBox(height: 20),
              for (var index = 0; index < items.length; index++) ...[
                _OthersMenuTile(
                  item: items[index],
                  onTap: () => _openItem(context, items[index]),
                ),
                if (index != items.length - 1) const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openItem(BuildContext context, OthersMenuItem item) async {
    if (item.title == 'Notifications') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const NotificationListView()),
      );
      return;
    }

    if (item.title == 'Settings') {
      await showAccountSettings(context);
      return;
    }

    _showMessage(context, '${item.title} is not connected yet.');
  }

  static Future<void> showAccountSettings(BuildContext context) async {
    final action = await showModalBottomSheet<_SettingsAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.navy,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        key: const Key('settings-options-sheet'),
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (context, scrollController) => SafeArea(
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.maxContentWidth,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Settings', style: AppTypography.pageTitle),
                    const SizedBox(height: 6),
                    const Text(
                      'Manage your sign-in security or review account options.',
                      style: AppTypography.description,
                    ),
                    const SizedBox(height: 20),
                    _SettingsOptionTile(
                      key: const Key('settings-change-password'),
                      title: 'Change password',
                      description:
                          'Update the password you use to sign in to TeleGas.',
                      icon: Icons.lock_reset_outlined,
                      onTap: () => Navigator.of(
                        sheetContext,
                      ).pop(_SettingsAction.changePassword),
                    ),
                    const SizedBox(height: 12),
                    _SettingsOptionTile(
                      key: const Key('settings-delete-account'),
                      title: 'Delete account',
                      description:
                          'Review the account deletion and sign-out options.',
                      icon: Icons.delete_outline,
                      onTap: () => Navigator.of(
                        sheetContext,
                      ).pop(_SettingsAction.deleteAccount),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }

    if (action == _SettingsAction.changePassword) {
      final message = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.navy,
        builder: (_) => const _ChangePasswordSheet(),
      );
      if (context.mounted && message != null) {
        _showMessage(context, message);
      }
      return;
    }

    await _confirmDeleteAccount(context);
  }

  static Future<void> _confirmDeleteAccount(BuildContext context) async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('settings-delete-account-dialog'),
        backgroundColor: AppColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Delete account?',
          style: TextStyle(
            fontFamily: AppTypography.headingFontFamily,
            color: AppColors.white,
            fontFamily: AppTypography.headingFontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'Account deletion is not connected yet. Choosing Yes will return '
          'you to Login; your account and data will not be deleted.',
          style: AppTypography.description,
        ),
        actions: [
          TextButton(
            key: const Key('settings-delete-account-no'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'No',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          FilledButton(
            key: const Key('settings-delete-account-yes'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.white,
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

enum _SettingsAction { changePassword, deleteAccount }

class _SettingsOptionTile extends StatelessWidget {
  const _SettingsOptionTile({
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
      color: AppColors.mediumBlue,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                color: AppColors.white,
                child: Icon(icon, color: AppColors.brightBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.cardTitle),
                    const SizedBox(height: 4),
                    Text(description, style: AppTypography.cardDescription),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.white, size: 25),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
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

  String? _validateOldPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your old password';
    }
    return null;
  }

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
        padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + bottomInset),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.maxContentWidth,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Change password', style: AppTypography.pageTitle),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter your current password, then choose and confirm a '
                    'new one.',
                    style: AppTypography.description,
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ],
                  const SizedBox(height: 22),
                  _passwordField(
                    key: const Key('settings-old-password'),
                    label: 'Old password',
                    controller: _oldPasswordController,
                    validator: _validateOldPassword,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  _passwordField(
                    key: const Key('settings-new-password'),
                    label: 'New password',
                    controller: _newPasswordController,
                    validator: _validateNewPassword,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  _passwordField(
                    key: const Key('settings-confirm-password'),
                    label: 'Confirm new password',
                    controller: _confirmPasswordController,
                    validator: _validateConfirmation,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      key: const Key('settings-change-password-submit'),
                      onPressed: _isSubmitting ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Text('Submit'),
                    ),
                  ),
                  TextButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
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
    required TextInputAction textInputAction,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      style: const TextStyle(color: AppColors.white, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textMuted),
        prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.mediumBlue.withValues(alpha: 0.55),
        errorStyle: AppTypography.formError,
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFFFB4AB)),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFFFB4AB)),
        ),
        enabledBorder: InputBorder.none,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }
}

class _OthersMenuTile extends StatelessWidget {
  const _OthersMenuTile({required this.item, required this.onTap});

  final OthersMenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imageAsset = item.imageAsset;

    return Material(
      color: AppColors.mediumBlue,
      child: InkWell(
        key: Key('others-${item.title.toLowerCase().replaceAll(' ', '-')}'),
        onTap: onTap,
        child: SizedBox(
          height: 84,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  color: AppColors.white,
                  child: imageAsset == null
                      ? Icon(item.icon, color: AppColors.brightBlue, size: 25)
                      : Padding(
                          padding: const EdgeInsets.all(15),
                          child: Image.asset(
                            imageAsset,
                            key: Key(
                              'others-image-${item.title.toLowerCase().replaceAll(' ', '-')}',
                            ),
                            width: 25,
                            height: 25,
                            fit: BoxFit.contain,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardDescription,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.white,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
