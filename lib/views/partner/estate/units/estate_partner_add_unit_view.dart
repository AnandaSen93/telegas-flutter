import 'package:flutter/material.dart';

import '../../../../shared/theme/app_design.dart';
import '../profile/estate_partner_profile_provider.dart';
import 'estate_partner_units_provider.dart';

import '../../../../shared/theme/app_design.dart';

class EstatePartnerAddUnitView extends StatefulWidget {
  const EstatePartnerAddUnitView({super.key, this.unit});

  final EstateHousingUnit? unit;

  @override
  State<EstatePartnerAddUnitView> createState() =>
      _EstatePartnerAddUnitViewState();
}

class _EstatePartnerAddUnitViewState extends State<EstatePartnerAddUnitView> {
  static const _background = Color(0xFFFFF4EE);
  static const _orange = Color(0xFFFF5A12);
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _border = Color(0xFFE7DCD5);
  static const _countries = [
    'Ghana',
    'Nigeria',
    'Kenya',
    'United Kingdom',
    'United States',
  ];

  final _formKey = GlobalKey<FormState>();
  String? _city;
  String? _region;
  String? _country = 'Ghana';

  bool get _isEditing => widget.unit != null;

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
                      key: const Key('estate-add-unit-back'),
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
                          _isEditing ? 'Update Estate' : 'Add Estate',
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
                              ? 'Update details for ${widget.unit!.unitNumber}.'
                              : 'Enter estate and contact details.',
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
                  key: const Key('estate-add-unit-form-scroll'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.unit case final unit?) _unitSummary(unit),
                      _textField(
                        keyName: 'estate-add-unit-estate-name',
                        label: 'Estate name *',
                        validator: _requiredValidator('Enter an estate name'),
                      ),
                      _textField(
                        keyName: 'estate-add-unit-estate-code',
                        label: 'Estate code',
                        validator: _validateEstateCode,
                      ),
                      _textField(
                        keyName: 'estate-add-unit-manager',
                        label: 'Manager / Contact person *',
                        validator: _requiredValidator(
                          'Enter a manager or contact person',
                        ),
                      ),
                      _textField(
                        keyName: 'estate-add-unit-contact-email',
                        label: 'Contact email',
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                      ),
                      _textField(
                        keyName: 'estate-add-unit-contact-phone',
                        label: 'Contact phone',
                        keyboardType: TextInputType.phone,
                        validator: _validatePhone,
                      ),
                      _textField(
                        keyName: 'estate-add-unit-address',
                        label: 'Address *',
                        validator: _requiredValidator('Enter an address'),
                      ),
                      _dropdown(
                        keyName: 'estate-add-unit-city',
                        label: 'City *',
                        value: _city,
                        items: EstatePartnerProfileProvider.cities,
                        onChanged: (value) => setState(() => _city = value),
                        validator: (value) =>
                            value == null ? 'Select a city' : null,
                      ),
                      _dropdown(
                        keyName: 'estate-add-unit-region',
                        label: 'State / Region',
                        value: _region,
                        items: EstatePartnerProfileProvider.regions,
                        onChanged: (value) => setState(() => _region = value),
                      ),
                      _dropdown(
                        keyName: 'estate-add-unit-country',
                        label: 'Country',
                        value: _country,
                        items: _countries,
                        onChanged: (value) => setState(() => _country = value),
                      ),
                      _textField(
                        keyName: 'estate-add-unit-postal-code',
                        label: 'Postal / Pincode',
                        keyboardType: TextInputType.text,
                      ),
                      /*
                        // 4th Dec 2026 hide after team discussion
                        _textField(
                          keyName: 'estate-add-unit-commission-rate',
                          label: 'Commission rate (%)',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _validateCommissionRate,
                        ),
                      */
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
                  key: const Key('estate-add-unit-submit'),
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Text(
                    _isEditing ? 'Update Estate' : 'Add Estate',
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

  Widget _unitSummary(EstateHousingUnit unit) {
    return Container(
      key: const Key('estate-add-unit-current-unit'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE9DF),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          const Icon(Icons.apartment_outlined, color: _orange, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  unit.unitNumber,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  unit.description,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            unit.statusLabel,
            style: const TextStyle(
              color: _orange,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required String keyName,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    FormFieldValidator<String>? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: Key(keyName),
        keyboardType: keyboardType,
        textCapitalization: keyboardType == TextInputType.text
            ? TextCapitalization.words
            : TextCapitalization.none,
        validator: validator,
        decoration: _decoration(label),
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
                ? 'Form is valid. Estate updates are not connected to estate services yet.'
                : 'Form is valid. Estate saving is not connected to estate services yet.',
          ),
        ),
      );
  }

  static FormFieldValidator<String> _requiredValidator(String message) =>
      (value) => value == null || value.trim().isEmpty ? message : null;

  static String? _validateEstateCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (!RegExp(r'^[A-Za-z0-9-]{3,20}$').hasMatch(value.trim())) {
      return 'Use 3 to 20 letters, numbers or hyphens';
    }
    return null;
  }

  static String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (!RegExp(r'^\+?[0-9\s()-]{7,20}$').hasMatch(value.trim())) {
      return 'Enter a valid phone number';
    }
    return null;
  }
}
