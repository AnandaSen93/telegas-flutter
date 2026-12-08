import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../shared/network/api_exception.dart';
import '../../../shared/network/app_api.dart';
import '../../../shared/theme/app_design.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../choose_app/choose_app_provider.dart';
import '../otp_verification/otp_verification_provider.dart';
import '../otp_verification/otp_verification_view.dart';
import 'register_provider.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  static const _registrationApps = [
    ChooseAppProvider.customerApp,
    ChooseAppProvider.partnerApp,
    ChooseAppProvider.distributorApp,
  ];
  static const _partnerTypes = [
    'DEVELOPER',
    'AGENT',
    'PROPERTY_MANAGER',
    'INSTALLER',
    'MARKETING_AFFILIATE',
    'OTHER',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _selectedPartnerType;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateName(String? name) {
    final value = name?.trim() ?? '';
    if (value.isEmpty) {
      return 'Full name is required';
    }
    if (value.length < 2) {
      return 'Enter a name with at least 2 characters';
    }
    return null;
  }

  String? _validateGender(String? gender) {
    if (gender == null || gender.isEmpty) {
      return 'Select your gender';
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

  String? _validateMobile(String? mobile) {
    final value = mobile?.trim() ?? '';
    if (value.isEmpty) {
      return 'Mobile number is required';
    }
    if (!RegExp(r'^\+?[0-9\s()-]+$').hasMatch(value)) {
      return 'Enter a valid mobile number';
    }

    final digitCount = value.replaceAll(RegExp(r'\D'), '').length;
    if (digitCount < 7 || digitCount > 15) {
      return 'Mobile number must contain 7 to 15 digits';
    }
    return null;
  }

  String? _validateAddress(String? address) {
    final value = address?.trim() ?? '';
    if (value.isEmpty) {
      return 'Address is required';
    }
    if (value.length < 5) {
      return 'Enter a more complete address';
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

  String? _validateConfirmPassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Please confirm your password';
    }
    if (password != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? _validateRole(String? role) {
    if (role == null || !_registrationApps.contains(role)) {
      return 'Select a role';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    final selectedApp = context.read<ChooseAppProvider>().selectedApp;
    final userType = switch (selectedApp) {
      ChooseAppProvider.customerApp => 'CUSTOMER',
      ChooseAppProvider.partnerApp => 'AFFILIATE',
      ChooseAppProvider.distributorApp => 'DISTRIBUTOR',
      _ => null,
    };
    if (userType == null) {
      _showError('Select a supported account type.');
      return;
    }

    final registrationBody = <String, Object?>{
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _mobileController.text.trim(),
      'address': _addressController.text.trim(),
      'password': _passwordController.text,
      'confirm_password': _confirmPasswordController.text,
      'user_type': userType,
      'terms_accepted': context.read<RegisterProvider>().termsAccepted,
      if (userType == 'AFFILIATE') 'partner_type': _selectedPartnerType,
    };
    final api = context.read<AppApi>();
    setState(() {
      _isSubmitting = true;
    });

    try {
      await api.sendPreRegistrationEmailVerification(
        email: _emailController.text.trim(),
      );
      if (!mounted) {
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => OtpVerificationProvider(),
            child: OtpVerificationView(
              email: _emailController.text.trim(),
              onVerified: () async {
                await api.register(body: registrationBody);
              },
            ),
          ),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) {
        _showError(error.message);
      }
    } on FormatException {
      if (mounted) {
        _showError('The server returned an invalid response.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final registerProvider = context.watch<RegisterProvider>();
    final chooseAppProvider = context.watch<ChooseAppProvider>();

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
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppLayout.pageInset,
                  16,
                  AppLayout.pageInset,
                  24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppLayout.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: AppBackButton(
                            tooltip: 'Back to login',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'Join TeleGas',
                          style: AppTypography.pageTitle,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Create your account to connect and manage your utilities.',
                          style: AppTypography.description,
                        ),
                        const SizedBox(height: 34),
                        _sectionTitle('Personal Information'),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('register-name'),
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          style: _fieldTextStyle,
                          decoration: _fieldDecoration(
                            hintText: 'Full Name',
                            prefixIcon: Icons.person_outline,
                          ),
                          validator: _validateName,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          key: const Key('register-gender'),
                          initialValue: null,
                          isExpanded: true,
                          dropdownColor: AppColors.navy,
                          style: _fieldTextStyle,
                          iconEnabledColor: AppColors.textMuted,
                          decoration: _fieldDecoration(
                            hintText: 'Gender',
                            prefixIcon: Icons.transgender,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Female',
                              child: Text('Female'),
                            ),
                            DropdownMenuItem(
                              value: 'Male',
                              child: Text('Male'),
                            ),
                            DropdownMenuItem(
                              value: 'Non-binary',
                              child: Text('Non-binary'),
                            ),
                            DropdownMenuItem(
                              value: 'Prefer not to say',
                              child: Text('Prefer not to say'),
                            ),
                          ],
                          onChanged: (_) {},
                          validator: _validateGender,
                        ),
                        const SizedBox(height: 28),
                        _sectionTitle('Contact Details'),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('register-email'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          style: _fieldTextStyle,
                          decoration: _fieldDecoration(
                            hintText: 'Email Address',
                            prefixIcon: Icons.mail_outline,
                          ),
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const Key('register-mobile'),
                          controller: _mobileController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          style: _fieldTextStyle,
                          decoration: _fieldDecoration(
                            hintText: 'Mobile Number',
                            prefixIcon: Icons.phone_iphone,
                          ),
                          validator: _validateMobile,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const Key('register-address'),
                          controller: _addressController,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [
                            AutofillHints.fullStreetAddress,
                          ],
                          style: _fieldTextStyle,
                          decoration: _fieldDecoration(
                            hintText: 'Address',
                            prefixIcon: Icons.location_on_outlined,
                          ),
                          validator: _validateAddress,
                        ),
                        const SizedBox(height: 28),
                        _sectionTitle('Account Security'),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('register-password'),
                          controller: _passwordController,
                          obscureText: !registerProvider.isPasswordVisible,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          style: _fieldTextStyle,
                          decoration: _fieldDecoration(
                            hintText: 'Password',
                            prefixIcon: Icons.shield_outlined,
                            suffixIcon: IconButton(
                              tooltip: registerProvider.isPasswordVisible
                                  ? 'Hide password'
                                  : 'Show password',
                              onPressed: context
                                  .read<RegisterProvider>()
                                  .togglePasswordVisibility,
                              icon: Icon(
                                registerProvider.isPasswordVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textMuted,
                                size: 20,
                              ),
                            ),
                          ),
                          validator: _validatePassword,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const Key('register-confirm-password'),
                          controller: _confirmPasswordController,
                          obscureText:
                              !registerProvider.isConfirmPasswordVisible,
                          textInputAction: TextInputAction.next,
                          style: _fieldTextStyle,
                          decoration: _fieldDecoration(
                            hintText: 'Confirm Password',
                            prefixIcon: Icons.shield_outlined,
                            suffixIcon: IconButton(
                              tooltip: registerProvider.isConfirmPasswordVisible
                                  ? 'Hide password'
                                  : 'Show password',
                              onPressed: context
                                  .read<RegisterProvider>()
                                  .toggleConfirmPasswordVisibility,
                              icon: Icon(
                                registerProvider.isConfirmPasswordVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textMuted,
                                size: 20,
                              ),
                            ),
                          ),
                          validator: _validateConfirmPassword,
                        ),
                        const SizedBox(height: 28),
                        _sectionTitle('Business / Partner Information'),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          key: const Key('register-role'),
                          initialValue:
                              _registrationApps.contains(
                                chooseAppProvider.selectedApp,
                              )
                              ? chooseAppProvider.selectedApp
                              : null,
                          isExpanded: true,
                          dropdownColor: AppColors.navy,
                          style: _fieldTextStyle,
                          iconEnabledColor: AppColors.textMuted,
                          decoration: _fieldDecoration(
                            hintText: 'Select Role',
                            prefixIcon: Icons.business_outlined,
                          ),
                          items: _registrationApps
                              .map(
                                (app) => DropdownMenuItem(
                                  value: app,
                                  child: Text(app),
                                ),
                              )
                              .toList(),
                          onChanged: (role) {
                            if (role != null) {
                              context.read<ChooseAppProvider>().selectApp(role);
                              if (role != ChooseAppProvider.partnerApp) {
                                setState(() {
                                  _selectedPartnerType = null;
                                });
                              }
                            }
                          },
                          validator: _validateRole,
                        ),
                        if (chooseAppProvider.selectedApp ==
                            ChooseAppProvider.partnerApp) ...[
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            key: const Key('register-partner-type'),
                            initialValue: _selectedPartnerType,
                            isExpanded: true,
                            dropdownColor: AppColors.navy,
                            style: _fieldTextStyle,
                            iconEnabledColor: AppColors.textMuted,
                            decoration: _fieldDecoration(
                              hintText: 'Partner Type',
                              prefixIcon: Icons.business_center_outlined,
                            ),
                            items: _partnerTypes
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(type.replaceAll('_', ' ')),
                                  ),
                                )
                                .toList(),
                            onChanged: (type) {
                              setState(() {
                                _selectedPartnerType = type;
                              });
                            },
                            validator: (type) =>
                                chooseAppProvider.selectedApp ==
                                        ChooseAppProvider.partnerApp &&
                                    type == null
                                ? 'Select a partner type'
                                : null,
                          ),
                        ],
                        const SizedBox(height: 26),
                        _sectionTitle('Terms & Conditions'),
                        FormField<bool>(
                          initialValue: registerProvider.termsAccepted,
                          validator: (accepted) => accepted == true
                              ? null
                              : 'Please accept the terms to continue',
                          builder: (field) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: Checkbox(
                                        key: const Key('register-terms'),
                                        value: field.value ?? false,
                                        activeColor: AppColors.accent,
                                        side: const BorderSide(
                                          color: AppColors.textMuted,
                                        ),
                                        onChanged: (accepted) {
                                          final value = accepted ?? false;
                                          field.didChange(value);
                                          context
                                              .read<RegisterProvider>()
                                              .setTermsAccepted(value);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 3),
                                        child: Text(
                                          'I agree to the Terms of Service and Privacy Policy.',
                                          style: AppTypography.footer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (field.errorText != null)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 36,
                                      top: 4,
                                    ),
                                    child: Text(
                                      field.errorText!,
                                      style: const TextStyle(
                                        color: Color(0xFFFFB4AB),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          key: const Key('register-submit'),
                          height: 46,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submit,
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
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Create Account'),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward, size: 19),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: AppTypography.footer,
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.accent,
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 14,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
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

  static Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: AppTypography.fontFamily,
        color: AppColors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }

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
