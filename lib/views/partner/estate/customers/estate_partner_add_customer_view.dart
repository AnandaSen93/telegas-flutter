import 'package:flutter/material.dart';

import '../../../../shared/theme/app_design.dart';
import '../profile/estate_partner_profile_provider.dart';

import '../../../../shared/theme/app_design.dart';

class EstatePartnerAddCustomerView extends StatefulWidget {
  const EstatePartnerAddCustomerView({
    super.key,
    required this.estateName,
    required this.estateCode,
    required this.estateRegion,
    this.customerName,
    this.assignedUnit,
  });

  final String estateName;
  final String estateCode;
  final String estateRegion;
  final String? customerName;
  final String? assignedUnit;

  @override
  State<EstatePartnerAddCustomerView> createState() =>
      _EstatePartnerAddCustomerViewState();
}

class _EstatePartnerAddCustomerViewState
    extends State<EstatePartnerAddCustomerView> {
  static const _background = Color(0xFFFFF4EE);
  static const _orange = Color(0xFFFF5A12);
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _border = Color(0xFFE7DCD5);
  // 4th Dec 2026 hide after team discussion
  // static const _affiliatedPartners = [
  //   'Manager - Hillcrest Estate (AFF-VSTWJ3)',
  //   'Jenny Mensah (TG-MERIDIAN-104)',
  // ];
  static const _units = [
    'Estate A04',
    'Estate B05',
    'Estate B14',
    'Estate C08',
    'Estate D22',
  ];
  static const _countries = [
    'Ghana',
    'Nigeria',
    'Kenya',
    'United Kingdom',
    'United States',
  ];

  final _formKey = GlobalKey<FormState>();
  String? _gender;
  // 4th Dec 2026 hide after team discussion
  // String? _affiliatedPartner;
  String? _unit;
  String? _city;
  String? _region;
  String? _country = 'Ghana';

  bool get _isEditing => widget.customerName != null;

  @override
  void initState() {
    super.initState();
    _unit = widget.assignedUnit;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 18, 12),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const Key('estate-add-customer-back'),
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: _ink,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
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
                        const SizedBox(height: 2),
                        Text(
                          _isEditing
                              ? 'Update customer details for your estate.'
                              : 'Enter customer details for your estate.',
                          style: const TextStyle(color: _muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  key: const Key('estate-add-customer-form-scroll'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _textField(
                        keyName: 'estate-add-customer-name',
                        label: 'Full name *',
                        initialValue: widget.customerName ?? '',
                        validator: _requiredValidator(
                          'Enter the customer name',
                        ),
                      ),
                      _textField(
                        keyName: 'estate-add-customer-email',
                        label: 'Email address *',
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                      ),
                      _textField(
                        keyName: 'estate-add-customer-phone',
                        label: 'Phone number *',
                        keyboardType: TextInputType.phone,
                        validator: _validatePhone,
                      ),
                      _textField(
                        keyName: 'estate-add-customer-alternate-phone',
                        label: 'Alternate phone',
                        keyboardType: TextInputType.phone,
                        validator: _optionalPhoneValidator,
                      ),
                      _dateOfBirthField(),
                      _dropdown(
                        keyName: 'estate-add-customer-gender',
                        label: 'Gender',
                        value: _gender,
                        items: EstatePartnerProfileProvider.genders,
                        onChanged: (value) => setState(() => _gender = value),
                      ),
                      _estateDetailsField(),
                      /*
                        // 4th Dec 2026 hide after team discussion
                      _dropdown(
                        keyName: 'estate-add-customer-affiliated-partner',
                        label: 'Affiliated partner',
                        value: _affiliatedPartner,
                        items: _affiliatedPartners,
                        onChanged: (value) =>
                            setState(() => _affiliatedPartner = value),
                      ),
                      */
                      _dropdown(
                        keyName: 'estate-add-customer-unit',
                        label: 'Assigned Estate',
                        value: _unit,
                        items: _units,
                        onChanged: (value) => setState(() => _unit = value),
                      ),
                      _textField(
                        keyName: 'estate-add-customer-address-line-1',
                        label: 'Address line 1 *',
                        validator: _requiredValidator('Enter address line 1'),
                      ),
                      _textField(
                        keyName: 'estate-add-customer-address-line-2',
                        label: 'Address line 2',
                      ),
                      _dropdown(
                        keyName: 'estate-add-customer-city',
                        label: 'City *',
                        value: _city,
                        items: EstatePartnerProfileProvider.cities,
                        onChanged: (value) => setState(() => _city = value),
                        validator: (value) =>
                            value == null ? 'Select a city' : null,
                      ),
                      _dropdown(
                        keyName: 'estate-add-customer-region',
                        label: 'State / Region',
                        value: _region,
                        items: EstatePartnerProfileProvider.regions,
                        onChanged: (value) => setState(() => _region = value),
                      ),
                      _textField(
                        keyName: 'estate-add-customer-pincode',
                        label: 'Pincode *',
                        validator: _requiredValidator('Enter a pincode'),
                      ),
                      _dropdown(
                        keyName: 'estate-add-customer-country',
                        label: 'Country',
                        value: _country,
                        items: _countries,
                        onChanged: (value) => setState(() => _country = value),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  key: const Key('estate-add-customer-submit'),
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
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
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required String keyName,
    required String label,
    String initialValue = '',
    TextInputType keyboardType = TextInputType.text,
    FormFieldValidator<String>? validator,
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
        decoration: _decoration(label),
      ),
    );
  }

  Widget _dateOfBirthField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FormField<DateTime>(
        key: const Key('estate-add-customer-date-of-birth'),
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
                    primary: _orange,
                    onPrimary: Colors.white,
                  ),
                ),
                child: child!,
              ),
            );
            if (selectedDate != null) {
              field.didChange(selectedDate);
            }
          },
          child: InputDecorator(
            decoration: _decoration('Date of birth').copyWith(
              suffixIcon: const Icon(
                Icons.calendar_month_outlined,
                color: _orange,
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

  Widget _estateDetailsField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        key: const Key('estate-add-customer-estate-details'),
        decoration: _decoration('Estate details'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.estateName,
              style: const TextStyle(
                color: _ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${widget.estateCode} · ${widget.estateRegion}',
              style: const TextStyle(color: _muted, fontSize: 12),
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
      borderSide: const BorderSide(color: _orange, width: 1.4),
    ),
  );

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Form is valid. Customer updates are not connected to estate services yet.'
                : 'Form is valid. Customer saving is not connected to estate services yet.',
          ),
        ),
      );
  }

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
