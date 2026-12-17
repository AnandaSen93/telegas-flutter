import 'package:flutter/material.dart';

import '../../../shared/theme/app_design.dart';

Future<void> showDistributorAddTechnicianSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const DistributorAddTechnicianSheet(),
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
  static const _cities = ['Accra', 'Tema', 'Kumasi'];
  static const _regions = [
    'Greater Accra',
    'Ashanti',
    'Central',
    'Eastern',
    'Northern',
  ];
  static const _countries = [
    'Ghana',
    'Nigeria',
    'Kenya',
    'United Kingdom',
    'United States',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _pincodeController = TextEditingController();
  String? _gender;
  String? _city;
  String? _region;
  String? _country = 'Ghana';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: FractionallySizedBox(
        heightFactor: 0.88,
        child: Material(
          key: const Key('distributor-add-technician-sheet'),
          color: _background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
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
                Expanded(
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
                          _textField(
                            keyName: 'distributor-technician-name',
                            controller: _nameController,
                            label: 'Full name',
                            icon: Icons.person_outline,
                            validator: _validateName,
                            textCapitalization: TextCapitalization.words,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            key: const Key('distributor-technician-gender'),
                            initialValue: _gender,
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
                            onChanged: (value) =>
                                setState(() => _gender = value),
                            validator: (value) =>
                                value == null ? 'Select gender' : null,
                            decoration:
                                _decoration(
                                  label: 'Gender',
                                  icon: Icons.transgender,
                                ).copyWith(
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.all(15),
                                    child: Image.asset(
                                      'assets/images/gender_icon.png',
                                      width: 20,
                                      height: 20,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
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
                          const SizedBox(height: 12),
                          const Text(
                            'Address Information',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _textField(
                            keyName: 'distributor-technician-address-line-1',
                            controller: _addressLine1Controller,
                            label: 'Address line 1 *',
                            icon: Icons.location_on_outlined,
                            validator: _validateAddressLine1,
                            textCapitalization: TextCapitalization.sentences,
                          ),
                          const SizedBox(height: 12),
                          _textField(
                            keyName: 'distributor-technician-address-line-2',
                            controller: _addressLine2Controller,
                            label: 'Address line 2',
                            icon: Icons.location_on_outlined,
                            validator: (_) => null,
                            textCapitalization: TextCapitalization.sentences,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            key: const Key(
                              'distributor-technician-address-city',
                            ),
                            initialValue: _city,
                            items: _cities
                                .map(
                                  (city) => DropdownMenuItem(
                                    value: city,
                                    child: Text(city),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() => _city = value),
                            validator: (value) =>
                                value == null ? 'Select a city' : null,
                            decoration: _decoration(
                              label: 'City *',
                              icon: Icons.location_city_outlined,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            key: const Key(
                              'distributor-technician-address-region',
                            ),
                            initialValue: _region,
                            items: _regions
                                .map(
                                  (region) => DropdownMenuItem(
                                    value: region,
                                    child: Text(region),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _region = value),
                            decoration: _decoration(
                              label: 'State / Region',
                              icon: Icons.map_outlined,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _textField(
                            keyName: 'distributor-technician-address-pincode',
                            controller: _pincodeController,
                            label: 'Pincode *',
                            icon: Icons.local_post_office_outlined,
                            validator: _validatePincode,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            key: const Key(
                              'distributor-technician-address-country',
                            ),
                            initialValue: _country,
                            items: _countries
                                .map(
                                  (country) => DropdownMenuItem(
                                    value: country,
                                    child: Text(country),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _country = value),
                            decoration: _decoration(
                              label: 'Country',
                              icon: Icons.public_outlined,
                            ),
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
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text(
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
            onPressed: () => Navigator.of(context).pop(),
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
                    fontFamily: AppTypography.headingFontFamily,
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

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Technician added successfully.')),
      );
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

  static String? _validateAddressLine1(String? value) {
    final address = value?.trim() ?? '';
    if (address.isEmpty) {
      return 'Enter address line 1';
    }
    return address.length < 5 ? 'Enter a more complete address' : null;
  }

  static String? _validatePincode(String? value) {
    final pincode = value?.trim() ?? '';
    return pincode.isEmpty ? 'Enter a pincode' : null;
  }
}
