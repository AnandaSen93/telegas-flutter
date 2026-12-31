import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_provider.dart';
import '../profile/estate_partner_profile_provider.dart';
import 'estate_partner_customers_api.dart';
import '../units/estate_partner_estates_api.dart';

class EstatePartnerAddCustomerView extends StatefulWidget {
  const EstatePartnerAddCustomerView({
    super.key,
    required this.estateName,
    required this.estateCode,
    required this.estateRegion,
    this.estateId,
    this.customer,
    this.assignedUnit,
  });

  final String estateName;
  final String estateCode;
  final String estateRegion;
  final int? estateId;
  final EstatePartnerCustomer? customer;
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
  // ];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _alternatePhoneController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _regionController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _countryController = TextEditingController();
  String? _gender;
  // 4th Dec 2026 hide after team discussion
  // String? _affiliatedPartner;
  int? _selectedEstateId;
  Map<int, String> _estateOptions = const {};
  DateTime? _dateOfBirth;
  bool _isSubmitting = false;
  bool _isLoadingEstates = true;
  bool _estateLoadStarted = false;
  String? _estateLoadError;

  bool get _isEditing => widget.customer != null;

  List<String> get _genderOptions {
    final gender = _gender?.trim();
    if (gender == null ||
        gender.isEmpty ||
        EstatePartnerProfileProvider.genders.contains(gender)) {
      return EstatePartnerProfileProvider.genders;
    }
    return [...EstatePartnerProfileProvider.genders, gender];
  }

  @override
  void initState() {
    super.initState();
    final customer = widget.customer;
    _nameController.text = customer?.name ?? '';
    _emailController.text = customer?.email ?? '';
    _phoneController.text = customer?.phone ?? '';
    _alternatePhoneController.text = customer?.alternatePhone ?? '';
    _addressLine1Controller.text = customer?.addressLine1 ?? '';
    _addressLine2Controller.text = customer?.addressLine2 ?? '';
    _cityController.text = customer?.city ?? '';
    _regionController.text = customer?.stateRegion ?? '';
    _postalCodeController.text = customer?.postalCode ?? '';
    _countryController.text = customer?.country ?? 'Ghana';
    _gender = customer?.gender;
    _dateOfBirth = DateTime.tryParse(customer?.dateOfBirth ?? '');
    _selectedEstateId = customer?.estateId ?? widget.estateId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_estateLoadStarted) return;
    _estateLoadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadEstates();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _alternatePhoneController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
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
                        controller: _nameController,
                        validator: _requiredValidator(
                          'Enter the customer name',
                        ),
                      ),
                      _textField(
                        keyName: 'estate-add-customer-email',
                        label: 'Email address *',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                      ),
                      _textField(
                        keyName: 'estate-add-customer-phone',
                        label: 'Phone number *',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: _validatePhone,
                      ),
                      _textField(
                        keyName: 'estate-add-customer-alternate-phone',
                        label: 'Alternate phone',
                        controller: _alternatePhoneController,
                        keyboardType: TextInputType.phone,
                        validator: _optionalPhoneValidator,
                      ),
                      _dateOfBirthField(),
                      _dropdown(
                        keyName: 'estate-add-customer-gender',
                        label: 'Gender',
                        value: _gender,
                        items: _genderOptions,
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
                      _estateDropdown(),
                      if (_estateLoadError != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _estateLoadError!,
                                  style: const TextStyle(
                                    color: Color(0xFFB3261E),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _isLoadingEstates
                                    ? null
                                    : _loadEstates,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      _textField(
                        keyName: 'estate-add-customer-address-line-1',
                        label: 'Address line 1 *',
                        controller: _addressLine1Controller,
                        validator: _requiredValidator('Enter address line 1'),
                      ),
                      _textField(
                        keyName: 'estate-add-customer-address-line-2',
                        label: 'Address line 2',
                        controller: _addressLine2Controller,
                      ),
                      _textField(
                        keyName: 'estate-add-customer-city',
                        label: 'City *',
                        controller: _cityController,
                        validator: _requiredValidator('Enter a city'),
                      ),
                      _textField(
                        keyName: 'estate-add-customer-region',
                        label: 'State / Region',
                        controller: _regionController,
                      ),
                      _textField(
                        keyName: 'estate-add-customer-pincode',
                        label: 'Pincode *',
                        controller: _postalCodeController,
                        validator: _requiredValidator('Enter a pincode'),
                      ),
                      _textField(
                        keyName: 'estate-add-customer-country',
                        label: 'Country',
                        controller: _countryController,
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
    required TextEditingController controller,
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

  Widget _dateOfBirthField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FormField<DateTime>(
        key: const Key('estate-add-customer-date-of-birth'),
        initialValue: _dateOfBirth,
        onSaved: (value) => _dateOfBirth = value,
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

  Widget _estateDropdown() {
    final estateOptions = Map<int, String>.of(_estateOptions);
    final selectedEstateId = _selectedEstateId;
    if (selectedEstateId != null &&
        !estateOptions.containsKey(selectedEstateId)) {
      estateOptions[selectedEstateId] = widget.estateName;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<int>(
        key: const Key('estate-add-customer-unit'),
        initialValue: _selectedEstateId,
        isExpanded: true,
        style: const TextStyle(color: _ink, fontSize: 14),
        iconEnabledColor: _muted,
        decoration: _decoration('Assigned Estate').copyWith(
          hintText: _isLoadingEstates ? 'Loading estates...' : 'Select estate',
        ),
        items: [
          for (final entry in estateOptions.entries)
            DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        ],
        onChanged: _isLoadingEstates || estateOptions.isEmpty
            ? null
            : (value) => setState(() => _selectedEstateId = value),
      ),
    );
  }

  Future<void> _loadEstates() async {
    final accessToken = context.read<AuthSessionProvider>().accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      setState(() {
        _estateLoadError =
            'Your login session has expired. Please sign in again.';
        _isLoadingEstates = false;
      });
      return;
    }

    setState(() {
      _estateLoadError = null;
      _isLoadingEstates = true;
    });
    try {
      final page = await context.read<EstatePartnerEstatesApi>().getEstates(
        accessToken: accessToken,
        page: 1,
        pageSize: 20,
      );
      if (!mounted) return;
      final estates = {
        for (final estate in page.items) estate.id: estate.estateName,
      };
      var selectedEstateId = widget.estateId;
      if (selectedEstateId == null) {
        final preferredName =
            widget.assignedUnit?.trim() ?? widget.estateName.trim();
        for (final entry in estates.entries) {
          if (entry.value == preferredName) {
            selectedEstateId = entry.key;
            break;
          }
        }
      }
      setState(() {
        _estateOptions = estates;
        _selectedEstateId = selectedEstateId;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _estateLoadError = error.toString());
    } finally {
      if (mounted) setState(() => _isLoadingEstates = false);
    }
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
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final customer = widget.customer;
    if (customer != null && customer.id == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to update customer: customer ID is missing.'),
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

    _formKey.currentState!.save();
    setState(() => _isSubmitting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final api = context.read<EstatePartnerCustomersApi>();
      if (customer == null) {
        await api.addCustomer(
          accessToken: accessToken,
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          alternatePhone: _alternatePhoneController.text,
          dateOfBirth: _dateOfBirth,
          gender: _gender,
          addressLine1: _addressLine1Controller.text,
          addressLine2: _addressLine2Controller.text,
          city: _cityController.text,
          stateRegion: _regionController.text,
          postalCode: _postalCodeController.text,
          country: _countryController.text,
          estateId: _selectedEstateId,
        );
      } else {
        await api.updateCustomer(
          accessToken: accessToken,
          customerId: customer.id!,
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          alternatePhone: _alternatePhoneController.text,
          dateOfBirth: _dateOfBirth,
          gender: _gender,
          status: customer.status ?? 'ACTIVE',
          addressType: customer.addressType ?? 'RESIDENTIAL',
          addressLine1: _addressLine1Controller.text,
          addressLine2: _addressLine2Controller.text,
          landmark: customer.landmark,
          city: _cityController.text,
          stateRegion: _regionController.text,
          postalCode: _postalCodeController.text,
          country: _countryController.text,
          estateId: _selectedEstateId,
          unitNumber: customer.unitNumber,
          blockName: customer.blockName,
          floor: customer.floor,
          meterNumber: customer.meterNumber,
          referralCode: customer.referralCode,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Exception catch (error) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
