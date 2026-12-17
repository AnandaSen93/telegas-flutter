import 'package:flutter/material.dart';

import '../../../../shared/theme/app_design.dart';
import 'referral_affiliate_customers_provider.dart';
import '../profile/referral_affiliate_profile_provider.dart';

import '../../../../shared/theme/app_design.dart';

class ReferralAffiliateAddCustomerSheet extends StatefulWidget {
  const ReferralAffiliateAddCustomerSheet({super.key, this.customer});

  final ReferralAffiliateCustomer? customer;

  @override
  State<ReferralAffiliateAddCustomerSheet> createState() =>
      _ReferralAffiliateAddCustomerSheetState();
}

class _ReferralAffiliateAddCustomerSheetState
    extends State<ReferralAffiliateAddCustomerSheet> {
  static const _blue = Color(0xFF0690D1);
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _border = Color(0xFFDCE8F1);
  /*
    // 4th Dec 2026 hide after team discussion
    static const _estates = [
      'Sunset Heights 1795677257 (EST-1039)',
      'Cantonments Gardens (TG-EST-001)',
    ];
    static const _units = [
      'Estate A04',
      'Estate B05',
      'Estate B14',
      'Estate C08',
      'Estate D22',
    ];
  */
  static const _countries = [
    'Ghana',
    'Nigeria',
    'Kenya',
    'United Kingdom',
    'United States',
  ];

  final _formKey = GlobalKey<FormState>();
  String? _gender;
  String? _estate;
  String? _assignedUnit;
  String? _city;
  String? _state;
  String? _country = 'Ghana';
  DateTime? _dateOfBirth;
  String _name = '';
  String _email = '';
  String _phoneNumber = '';
  String _alternatePhone = '';
  String _addressLine1 = '';
  String _addressLine2 = '';
  String _pincode = '';

  bool get _isEditing => widget.customer != null;

  @override
  void initState() {
    super.initState();
    final customer = widget.customer;
    _gender = customer?.gender;
    _estate = customer?.estate;
    _assignedUnit = customer?.assignedUnit;
    _city = customer?.city;
    _state = customer?.state;
    _country = customer == null ? 'Ghana' : customer.country;
    _dateOfBirth = customer?.dateOfBirth;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.9),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    key: const Key('affiliate-add-customer-form-scroll'),
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _textField(
                          keyName: 'affiliate-add-customer-name',
                          label: 'Full name *',
                          initialValue: widget.customer?.name ?? '',
                          onSaved: (value) => _name = value?.trim() ?? '',
                          validator: _requiredValidator(
                            'Enter the customer name',
                          ),
                        ),
                        _textField(
                          keyName: 'affiliate-add-customer-email',
                          label: 'Email address *',
                          initialValue: widget.customer?.email ?? '',
                          keyboardType: TextInputType.emailAddress,
                          onSaved: (value) => _email = value?.trim() ?? '',
                          validator: _validateEmail,
                        ),
                        _textField(
                          keyName: 'affiliate-add-customer-phone',
                          label: 'Phone number *',
                          initialValue: widget.customer?.phoneNumber ?? '',
                          keyboardType: TextInputType.phone,
                          onSaved: (value) =>
                              _phoneNumber = value?.trim() ?? '',
                          validator: _validatePhone,
                        ),
                        _textField(
                          keyName: 'affiliate-add-customer-alternate-phone',
                          label: 'Alternate phone',
                          initialValue: widget.customer?.alternatePhone ?? '',
                          keyboardType: TextInputType.phone,
                          onSaved: (value) =>
                              _alternatePhone = value?.trim() ?? '',
                          validator: _optionalPhoneValidator,
                        ),
                        _dateOfBirthField(),
                        _dropdown(
                          keyName: 'affiliate-add-customer-gender',
                          label: 'Gender',
                          value: _gender,
                          items: ReferralAffiliateProfileProvider.genders,
                          onChanged: (value) => setState(() => _gender = value),
                        ),
                        _customerTypeField(),
                        /*
                          // 4th Dec 2026 hide after team discussion
                          _dropdown(
                            keyName: 'affiliate-add-customer-estate',
                            label: 'Assigned Estate *',
                            value: _estate,
                            items: _estates,
                            onChanged: (value) =>
                                setState(() => _estate = value),
                            validator: (value) =>
                                value == null ? 'Select an estate' : null,
                          ),
                          _dropdown(
                            keyName: 'affiliate-add-customer-unit',
                            label: 'Assigned Estate',
                            value: _assignedUnit,
                            items: _units,
                            onChanged: (value) =>
                                setState(() => _assignedUnit = value),
                          ),
                        */
                        _textField(
                          keyName: 'affiliate-add-customer-address-line-1',
                          label: 'Address line 1 *',
                          initialValue: widget.customer?.addressLine1 ?? '',
                          onSaved: (value) =>
                              _addressLine1 = value?.trim() ?? '',
                          validator: _requiredValidator('Enter address line 1'),
                        ),
                        _textField(
                          keyName: 'affiliate-add-customer-address-line-2',
                          label: 'Address line 2',
                          initialValue: widget.customer?.addressLine2 ?? '',
                          onSaved: (value) =>
                              _addressLine2 = value?.trim() ?? '',
                        ),
                        _dropdown(
                          keyName: 'affiliate-add-customer-city',
                          label: 'City *',
                          value: _city,
                          items: ReferralAffiliateProfileProvider.cities,
                          onChanged: (value) => setState(() => _city = value),
                          validator: (value) =>
                              value == null ? 'Select a city' : null,
                        ),
                        _dropdown(
                          keyName: 'affiliate-add-customer-state',
                          label: 'State',
                          value: _state,
                          items: ReferralAffiliateProfileProvider.regions,
                          onChanged: (value) => setState(() => _state = value),
                        ),
                        _textField(
                          keyName: 'affiliate-add-customer-pincode',
                          label: 'Pincode *',
                          initialValue: widget.customer?.pincode ?? '',
                          keyboardType: TextInputType.text,
                          onSaved: (value) => _pincode = value?.trim() ?? '',
                          validator: _requiredValidator('Enter a pincode'),
                        ),
                        _dropdown(
                          keyName: 'affiliate-add-customer-country',
                          label: 'Country',
                          value: _country,
                          items: _countries,
                          onChanged: (value) =>
                              setState(() => _country = value),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      key: const Key('affiliate-add-customer-submit'),
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: _blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        _isEditing ? 'Save Changes' : 'Add Customer',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 38,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFD7E1E9),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isEditing ? 'Update Customer' : 'Add Customer',
                      style: const TextStyle(
                        fontFamily: AppTypography.headingFontFamily,
                        color: _ink,
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      _isEditing
                          ? 'Update the customer details below.'
                          : 'Enter the customer details below.',
                      style: const TextStyle(color: _muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('affiliate-add-customer-close'),
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: _muted),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE7EEF3)),
      ],
    );
  }

  Widget _textField({
    required String keyName,
    required String label,
    String initialValue = '',
    TextInputType keyboardType = TextInputType.text,
    FormFieldValidator<String>? validator,
    FormFieldSetter<String>? onSaved,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: Key(keyName),
        initialValue: initialValue,
        keyboardType: keyboardType,
        textCapitalization: keyboardType == TextInputType.text
            ? TextCapitalization.words
            : TextCapitalization.none,
        validator: validator,
        onSaved: onSaved,
        decoration: _decoration(label),
      ),
    );
  }

  Widget _dateOfBirthField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FormField<DateTime>(
        key: const Key('affiliate-add-customer-date-of-birth'),
        initialValue: _dateOfBirth,
        builder: (field) => InkWell(
          onTap: () async {
            final today = DateTime.now();
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: field.value ?? DateTime(today.year - 25),
              firstDate: DateTime(1900),
              lastDate: DateTime(today.year, today.month, today.day),
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                    primary: _blue,
                    onPrimary: Colors.white,
                  ),
                ),
                child: child!,
              ),
            );
            if (selectedDate != null) {
              _dateOfBirth = selectedDate;
              field.didChange(selectedDate);
            }
          },
          child: InputDecorator(
            decoration: _decoration('Date of birth').copyWith(
              errorText: field.errorText,
              suffixIcon: const Icon(
                Icons.calendar_month_outlined,
                color: _blue,
                size: 20,
              ),
            ),
            child: Text(
              field.value == null ? 'Select date' : _formatDate(field.value!),
              style: TextStyle(
                color: field.value == null ? _muted : _ink,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _customerTypeField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        key: const Key('affiliate-add-customer-type'),
        decoration: _decoration('Customer type *'),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Affiliate / Partner',
              style: TextStyle(
                color: _ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Manager - Hillcrest Estate (AFF-VSTWJ3)',
              style: TextStyle(color: _muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown({
    required String keyName,
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    FormFieldValidator<String>? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: Key(keyName),
        initialValue: value,
        isExpanded: true,
        style: const TextStyle(color: _ink, fontSize: 14),
        iconEnabledColor: _muted,
        decoration: _decoration(label),
        items: [
          for (final item in items)
            DropdownMenuItem(value: item, child: Text(item)),
        ],
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: _muted, fontSize: 13),
    filled: true,
    fillColor: const Color(0xFFFAFCFE),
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
      borderSide: const BorderSide(color: _blue, width: 1.4),
    ),
  );

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    _formKey.currentState!.save();
    Navigator.of(context).pop(
      ReferralAffiliateCustomer(
        name: _name,
        reference: widget.customer?.reference ?? '',
        status: widget.customer?.status ?? AffiliateCustomerStatus.pending,
        note:
            widget.customer?.note ??
            (_isEditing ? null : 'Verification pending'),
        email: _email,
        phoneNumber: _phoneNumber,
        alternatePhone: _optionalValue(_alternatePhone),
        dateOfBirth: _dateOfBirth,
        gender: _gender,
        estate: _estate,
        assignedUnit: _assignedUnit,
        addressLine1: _addressLine1,
        addressLine2: _optionalValue(_addressLine2),
        city: _city,
        state: _state,
        pincode: _pincode,
        country: _country,
      ),
    );
  }

  static String? _optionalValue(String value) =>
      value.trim().isEmpty ? null : value.trim();

  static FormFieldValidator<String> _requiredValidator(String message) =>
      (value) => value == null || value.trim().isEmpty ? message : null;

  static String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter an email address';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter a phone number';
    }
    return _optionalPhoneValidator(value);
  }

  static String? _optionalPhoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (!RegExp(r'^\+?[0-9\s()-]{7,20}$').hasMatch(value.trim())) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}
