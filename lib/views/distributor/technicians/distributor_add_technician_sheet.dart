import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import 'distributor_technicians_api.dart';
import 'distributor_technicians_provider.dart';

Future<void> showDistributorAddTechnicianSheet(BuildContext context) {
  final authSession = context.read<AuthSessionProvider>();
  final techniciansApi = context.read<DistributorTechniciansApi>();
  final techniciansProvider = context.read<DistributorTechniciansProvider>();

  return showAppBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: 0.87,
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<AuthSessionProvider>.value(
                  value: authSession,
                ),
                Provider<DistributorTechniciansApi>.value(
                  value: techniciansApi,
                ),
                ChangeNotifierProvider<DistributorTechniciansProvider>.value(
                  value: techniciansProvider,
                ),
              ],
              child: const DistributorAddTechnicianSheet(),
            ),
          ),
        ),
      ),
    ),
  );
}

class DistributorAddTechnicianSheet extends StatefulWidget {
  const DistributorAddTechnicianSheet({super.key});

  @override
  State<DistributorAddTechnicianSheet> createState() =>
      _DistributorAddTechnicianSheetState();
}

class _DistributorAddTechnicianSheetState
    extends State<DistributorAddTechnicianSheet> {
  static const _background = Color(0xFFFFF4EE);
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _border = Color(0xFFE7DCD5);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Material(
          key: const Key('distributor-add-technician-sheet'),
          color: _background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8E1E8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                _header(context),
                const Divider(height: 1, color: Color(0xFFF0D7CA)),
                Flexible(
                  fit: FlexFit.loose,
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      key: const Key('distributor-add-technician-form-scroll'),
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Personal Information',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Updated as per API on 24 Dec 2026: only these
                          // three fields are supported for technician creation.
                          _textField(
                            keyName: 'distributor-technician-name',
                            controller: _nameController,
                            label: 'Full name',
                            icon: Icons.person_outline,
                            validator: _validateName,
                            textCapitalization: TextCapitalization.words,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Contact Details',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _textField(
                            keyName: 'distributor-technician-email',
                            controller: _emailController,
                            label: 'Email address',
                            icon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                          ),
                          const SizedBox(height: 12),
                          _textField(
                            keyName: 'distributor-technician-mobile',
                            controller: _mobileController,
                            label: 'Mobile number',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: _validateMobile,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      key: const Key('distributor-technician-submit'),
                      onPressed: _isSubmitting ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Add Technician',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 18, 12),
      child: Row(
        children: [
          IconButton(
            key: const Key('distributor-add-technician-back'),
            tooltip: 'Close',
            onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: _ink),
          ),
          const SizedBox(width: 6),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Technician',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFontFamily,
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Enter the technician basic information.',
                  style: TextStyle(color: _muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required String keyName,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      key: Key(keyName),
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      validator: validator,
      decoration: _decoration(label: label, icon: icon),
    );
  }

  InputDecoration _decoration({required String label, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _muted),
      prefixIcon: Icon(icon, color: _muted, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
      ),
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting || _formKey.currentState?.validate() != true) return;

    final accessToken = context.read<AuthSessionProvider>().accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your login session has expired. Please sign in again.',
          ),
        ),
      );
      return;
    }

    final api = context.read<DistributorTechniciansApi>();
    final provider = context.read<DistributorTechniciansProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSubmitting = true);
    try {
      await api.addTechnician(
        accessToken: accessToken,
        email: _emailController.text.trim(),
        name: _nameController.text.trim(),
        phone: _mobileController.text.trim(),
      );
      await provider.loadPage(
        api,
        accessToken: accessToken,
        page: 1,
        forceReload: true,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Technician added successfully.')),
        );
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  static String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Full name is required';
    }
    return name.length < 2 ? 'Enter a name with at least 2 characters' : null;
  }

  static String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? _validateMobile(String? value) {
    final mobile = value?.trim() ?? '';
    if (mobile.isEmpty) {
      return 'Mobile number is required';
    }
    if (!RegExp(r'^\+?[0-9\s()-]+$').hasMatch(mobile)) {
      return 'Enter a valid mobile number';
    }
    final digits = mobile.replaceAll(RegExp(r'\D'), '').length;
    if (digits < 7 || digits > 15) {
      return 'Mobile number must contain 7 to 15 digits';
    }
    return null;
  }
}
