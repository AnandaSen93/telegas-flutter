import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_provider.dart';
import 'estate_partner_estates_api.dart';
import 'estate_partner_units_provider.dart';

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

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _estateNameController;
  late final TextEditingController _estateCodeController;
  late final TextEditingController _contactPersonController;
  late final TextEditingController _contactEmailController;
  late final TextEditingController _contactPhoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _regionController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _countryController;
  var _isSubmitting = false;

  bool get _isEditing => widget.unit != null;

  @override
  void initState() {
    super.initState();
    final unit = widget.unit;
    _estateNameController = TextEditingController(text: unit?.unitNumber ?? '');
    _estateCodeController = TextEditingController(text: unit?.estateCode ?? '');
    _contactPersonController = TextEditingController(
      text: unit?.contactPerson ?? '',
    );
    _contactEmailController = TextEditingController(
      text: unit?.contactEmail ?? '',
    );
    _contactPhoneController = TextEditingController(
      text: unit?.contactPhone ?? '',
    );
    _addressController = TextEditingController(text: unit?.address ?? '');
    _cityController = TextEditingController(text: unit?.city ?? '');
    _regionController = TextEditingController(text: unit?.region ?? '');
    _postalCodeController = TextEditingController(text: unit?.postalCode ?? '');
    final country = unit?.country.trim() ?? '';
    _countryController = TextEditingController(
      text: country.isEmpty ? 'Ghana' : country,
    );
  }

  @override
  void dispose() {
    _estateNameController.dispose();
    _estateCodeController.dispose();
    _contactPersonController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _regionController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    super.dispose();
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
                      key: const Key('estate-add-unit-back'),
                      tooltip: 'Back',
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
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
                        controller: _estateNameController,
                        validator: _requiredValidator('Enter an estate name'),
                      ),
                      _textField(
                        keyName: 'estate-add-unit-estate-code',
                        label: 'Estate code',
                        controller: _estateCodeController,
                        validator: _validateEstateCode,
                      ),
                      _textField(
                        keyName: 'estate-add-unit-manager',
                        label: 'Manager / Contact person *',
                        controller: _contactPersonController,
                        validator: _requiredValidator(
                          'Enter a manager or contact person',
                        ),
                      ),
                      _textField(
                        keyName: 'estate-add-unit-contact-email',
                        label: 'Contact email',
                        controller: _contactEmailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                      ),
                      _textField(
                        keyName: 'estate-add-unit-contact-phone',
                        label: 'Contact phone',
                        controller: _contactPhoneController,
                        keyboardType: TextInputType.phone,
                        validator: _validatePhone,
                      ),
                      _textField(
                        keyName: 'estate-add-unit-address',
                        label: 'Address *',
                        controller: _addressController,
                        validator: _requiredValidator('Enter an address'),
                      ),
                      _textField(
                        keyName: 'estate-add-unit-city',
                        label: 'City *',
                        controller: _cityController,
                        validator: _requiredValidator('Enter a city'),
                      ),
                      _textField(
                        keyName: 'estate-add-unit-region',
                        label: 'State / Region',
                        controller: _regionController,
                      ),
                      _textField(
                        keyName: 'estate-add-unit-country',
                        label: 'Country',
                        controller: _countryController,
                      ),
                      _textField(
                        keyName: 'estate-add-unit-postal-code',
                        label: 'Postal / Pincode',
                        controller: _postalCodeController,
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
                  onPressed: _isSubmitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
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
                      : Text(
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
    TextEditingController? controller,
    TextInputType keyboardType = TextInputType.text,
    FormFieldValidator<String>? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: Key(keyName),
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: keyboardType == TextInputType.text
            ? TextCapitalization.words
            : TextCapitalization.none,
        validator: validator,
        decoration: _decoration(label),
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

  Future<void> _submit() async {
    if (_isSubmitting || _formKey.currentState?.validate() != true) return;

    final unit = widget.unit;
    if (_isEditing && unit?.id == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to update estate: estate ID is missing.'),
          ),
        );
      return;
    }

    final accessToken = context.read<AuthSessionProvider>().accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Your login session has expired. Please sign in again.',
            ),
          ),
        );
      return;
    }

    final estatesApi = context.read<EstatePartnerEstatesApi>();
    final unitsProvider = context.read<EstatePartnerUnitsProvider>();
    setState(() => _isSubmitting = true);
    try {
      final estateName = _estateNameController.text;
      final estateCode = _estateCodeController.text;
      final contactPerson = _contactPersonController.text;
      final contactPhone = _contactPhoneController.text;
      final contactEmail = _contactEmailController.text;
      final address = _addressController.text;
      final city = _cityController.text;
      final region = _regionController.text;
      final postalCode = _postalCodeController.text;
      final country = _countryController.text;
      if (unit == null) {
        await estatesApi.addEstate(
          accessToken: accessToken,
          estateName: estateName,
          estateCode: estateCode,
          contactPerson: contactPerson,
          contactPhone: contactPhone,
          contactEmail: contactEmail,
          address: address,
          city: city,
          region: region,
          postalCode: postalCode,
          country: country,
        );
      } else {
        await estatesApi.updateEstate(
          accessToken: accessToken,
          estateId: unit.id!,
          estateName: estateName,
          estateCode: estateCode,
          contactPerson: contactPerson,
          contactPhone: contactPhone,
          contactEmail: contactEmail,
          address: address,
          city: city,
          region: region,
          postalCode: postalCode,
          country: country,
        );
      }

      await unitsProvider.loadPage(
        estatesApi,
        accessToken: accessToken,
        page: unitsProvider.page,
        forceReload: true,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
