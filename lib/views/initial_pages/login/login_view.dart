import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../shared/network/api_exception.dart';
import '../../../shared/network/app_api.dart';
import '../../../shared/network/auth_session_provider.dart';
import '../../../shared/theme/app_design.dart';
import '../choose_app/choose_app_provider.dart';
import '../../customer/menu/menu_view.dart';
import '../../customer/role_home/role_home_placeholder_view.dart';
import '../../distributor/menu/distributor_menu_provider.dart';
import '../../distributor/menu/distributor_menu_view.dart';
import '../../distributor/notifications/distributor_notifications_provider.dart';
import '../../distributor/orders/distributor_orders_provider.dart';
import '../../distributor/profile/distributor_profile_provider.dart';
import '../../partner/partner_landing_view.dart';
import '../../technician/jobs/technician_jobs_provider.dart';
import '../../technician/menu/technician_menu_provider.dart';
import '../../technician/menu/technician_menu_view.dart';
import '../../technician/notifications/technician_notifications_provider.dart';
import '../../technician/profile/technician_profile_provider.dart';
import 'login_provider.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateRole(String? role) {
    if (role == null || !ChooseAppProvider.availableApps.contains(role)) {
      return 'Please select your role';
    }
    return null;
  }

  String? _validateEmail(String? email) {
    final value = email?.trim() ?? '';
    if (value.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    final selectedApp = context.read<ChooseAppProvider>().selectedApp;
    if (selectedApp == null ||
        !ChooseAppProvider.availableApps.contains(selectedApp)) {
      _showUnavailableMessage('Please select a valid app type.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await context.read<AppApi>().login(
        emailOrPhone: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }

      final accountApp = _appForUserType(response.data.user.userType);
      if (accountApp == null) {
        _showUnavailableMessage(
          'This account has an unsupported role: ${response.data.user.userType}.',
        );
        return;
      }
      if (accountApp != selectedApp) {
        _showUnavailableMessage(
          'This account belongs to ${accountApp.trim()}. '
          'Select that app and try again.',
        );
        return;
      }

      context.read<AuthSessionProvider>().save(response.data);
      _openApp(accountApp);
    } on ApiException catch (error) {
      if (mounted) {
        _showUnavailableMessage(error.message);
      }
    } on FormatException {
      if (mounted) {
        _showUnavailableMessage(
          'The server returned an invalid login response.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String? _appForUserType(String userType) {
    switch (userType.toUpperCase()) {
      case 'CUSTOMER':
        return ChooseAppProvider.customerApp;
      case 'AFFILIATE':
      case 'ESTATE_MANAGER':
        return ChooseAppProvider.partnerApp;
      case 'DISTRIBUTOR':
        return ChooseAppProvider.distributorApp;
      case 'TECHNICIAN':
        return ChooseAppProvider.technicianApp;
      default:
        return null;
    }
  }

  void _openApp(String selectedApp) {
    if (selectedApp == ChooseAppProvider.customerApp) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const MenuView()),
      );
      return;
    }

    if (selectedApp == ChooseAppProvider.partnerApp) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const PartnerLandingView()),
      );
      return;
    }

    if (selectedApp == ChooseAppProvider.distributorApp) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => DistributorMenuProvider(),
            child: ChangeNotifierProvider(
              create: (_) => DistributorOrdersProvider(),
              child: ChangeNotifierProvider(
                create: (_) => DistributorProfileProvider(),
                child: ChangeNotifierProvider(
                  create: (_) => DistributorNotificationsProvider(),
                  child: const DistributorMenuView(),
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }

    if (selectedApp == ChooseAppProvider.technicianApp) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => TechnicianMenuProvider(),
            child: ChangeNotifierProvider(
              create: (_) => TechnicianJobsProvider(),
              child: ChangeNotifierProvider(
                create: (_) => TechnicianProfileProvider(),
                child: ChangeNotifierProvider(
                  create: (_) => TechnicianNotificationsProvider(),
                  child: const TechnicianMenuView(),
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RoleHomePlaceholderView(role: selectedApp),
      ),
    );
  }

  void _showUnavailableMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetFormKey = GlobalKey<FormState>();
    final resetEmailController = TextEditingController(
      text: _emailController.text.trim(),
    );
    try {
      final submittedEmail = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          key: const Key('login-forgot-dialog'),
          backgroundColor: AppColors.navy,
          title: const Text(
            'Reset your password',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Form(
            key: resetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enter the email address linked to your TeleGas account. '
                  'If it is registered, password reset instructions can be sent '
                  'to that address.',
                  style: AppTypography.description,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  key: const Key('login-forgot-email'),
                  controller: resetEmailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  style: _fieldTextStyle,
                  decoration: _fieldDecoration(
                    hintText: 'Enter your email address',
                    prefixIcon: Icons.mail_outline,
                  ),
                  validator: _validateEmail,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              key: const Key('login-forgot-cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
            FilledButton(
              key: const Key('login-forgot-submit'),
              onPressed: () {
                if (!(resetFormKey.currentState?.validate() ?? false)) {
                  return;
                }
                Navigator.of(
                  dialogContext,
                ).pop(resetEmailController.text.trim());
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Submit'),
            ),
          ],
        ),
      );

      if (!mounted || submittedEmail == null) {
        return;
      }

      await context.read<AppApi>().forgotPassword(email: submittedEmail);
    } on ApiException catch (error) {
      if (mounted) {
        _showUnavailableMessage(error.message);
      }
    } on FormatException {
      if (mounted) {
        _showUnavailableMessage('The server returned an invalid response.');
      }
    } finally {
      resetEmailController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final chooseAppProvider = context.watch<ChooseAppProvider>();
    final loginProvider = context.watch<LoginProvider>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.mediumBlue, AppColors.blue],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppLayout.maxContentWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppLayout.pageInset,
                            vertical: 18,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(height: constraints.maxHeight * 0.045),
                              Center(
                                child: Image.asset(
                                  'assets/images/horizontal_logo.png',
                                  width: 300,
                                  height: 104,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              SizedBox(height: constraints.maxHeight * 0.19),
                              const Text(
                                'Welcome back',
                                style: AppTypography.pageTitle,
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Log in to monitor and manage\nyour TeleGas services.',
                                style: AppTypography.description,
                              ),
                              const SizedBox(height: 30),
                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    DropdownButtonFormField<String>(
                                      key: const Key('login-role'),
                                      initialValue:
                                          chooseAppProvider.selectedApp,
                                      isExpanded: true,
                                      dropdownColor: AppColors.navy,
                                      style: AppTypography.description,
                                      iconEnabledColor: AppColors.textMuted,
                                      decoration: _fieldDecoration(
                                        hintText: 'Select Your Role',
                                        prefixIcon:
                                            Icons.manage_accounts_outlined,
                                      ),
                                      items: ChooseAppProvider.availableApps
                                          .map(
                                            (app) => DropdownMenuItem(
                                              value: app,
                                              child: Text(app),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (role) {
                                        if (role != null) {
                                          context
                                              .read<ChooseAppProvider>()
                                              .selectApp(role);
                                        }
                                      },
                                      validator: _validateRole,
                                    ),
                                    const SizedBox(height: 20),
                                    TextFormField(
                                      key: const Key('login-email'),
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.email,
                                      ],
                                      autocorrect: false,
                                      style: _fieldTextStyle,
                                      decoration: _fieldDecoration(
                                        hintText: 'Enter your email',
                                        prefixIcon: Icons.mail_outline,
                                      ),
                                      validator: _validateEmail,
                                    ),
                                    const SizedBox(height: 20),
                                    TextFormField(
                                      key: const Key('login-password'),
                                      controller: _passwordController,
                                      obscureText:
                                          !loginProvider.isPasswordVisible,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      onFieldSubmitted: (_) => _submit(),
                                      style: _fieldTextStyle,
                                      decoration: _fieldDecoration(
                                        hintText: 'Enter your Password',
                                        prefixIcon: Icons.lock_outline,
                                        suffixIcon: IconButton(
                                          tooltip:
                                              loginProvider.isPasswordVisible
                                              ? 'Hide password'
                                              : 'Show password',
                                          onPressed: context
                                              .read<LoginProvider>()
                                              .togglePasswordVisibility,
                                          icon: Icon(
                                            loginProvider.isPasswordVisible
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            color: AppColors.textMuted,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      validator: _validatePassword,
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        key: const Key('login-forgot-password'),
                                        onPressed: _showForgotPasswordDialog,
                                        style: TextButton.styleFrom(
                                          foregroundColor: AppColors.accent,
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: const Text(
                                          'Forgot password?',
                                          style: TextStyle(
                                            color: AppColors.accent,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor: AppColors.accent,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: constraints.maxHeight * 0.085,
                                    ),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 46,
                                      child: ElevatedButton(
                                        onPressed: _isSubmitting
                                            ? null
                                            : _submit,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.accent,
                                          foregroundColor: AppColors.white,
                                          shape: const RoundedRectangleBorder(),
                                          textStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        child: _isSubmitting
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: AppColors.white,
                                                    ),
                                              )
                                            : const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text('Log in securely'),
                                                  SizedBox(width: 8),
                                                  Icon(
                                                    Icons.arrow_forward,
                                                    size: 19,
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      children: [
                                        const Text(
                                          'New to Telegas? ',
                                          style: AppTypography.footer,
                                        ),
                                        GestureDetector(
                                          onTap: () => Navigator.of(
                                            context,
                                          ).pushNamed('/register'),
                                          child: const Text(
                                            'Create Account',
                                            style: TextStyle(
                                              color: AppColors.accent,
                                              fontSize: 14,
                                              decoration:
                                                  TextDecoration.underline,
                                              decorationColor: AppColors.accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  static const _fieldTextStyle = TextStyle(
    fontFamily: AppTypography.fontFamily,
    color: AppColors.white,
    fontSize: 16,
  );

  InputDecoration _fieldDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: AppTypography.description,
      prefixIcon: Icon(prefixIcon, color: AppColors.textMuted, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.navy.withValues(alpha: 0.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFFFB4AB)),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFFFB4AB)),
      ),
    );
  }
}
