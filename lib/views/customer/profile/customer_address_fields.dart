import 'package:flutter/material.dart';

import '../../../shared/theme/app_design.dart';
import 'customer_profile_provider.dart';

class CustomerAddressFields extends StatelessWidget {
  const CustomerAddressFields({
    super.key,
    required this.keyPrefix,
    required this.city,
    required this.region,
    required this.address,
    required this.onCityChanged,
    required this.onRegionChanged,
    required this.onAddressChanged,
    this.readOnly = false,
  });

  final String keyPrefix;
  final String? city;
  final String? region;
  final String address;
  final ValueChanged<String?> onCityChanged;
  final ValueChanged<String?> onRegionChanged;
  final ValueChanged<String> onAddressChanged;
  final bool readOnly;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _dropdownField(
          key: Key('$keyPrefix-city'),
          hint: 'City',
          value: city,
          options: CustomerProfileProvider.cities,
          validator: readOnly
              ? (_) => null
              : (value) => value == null ? 'Select your city' : null,
          onChanged: onCityChanged,
          readOnly: readOnly,
        ),
        _dropdownField(
          key: Key('$keyPrefix-region'),
          hint: 'State',
          value: region,
          options: CustomerProfileProvider.regions,
          validator: readOnly
              ? (_) => null
              : (value) => value == null ? 'Select your state or region' : null,
          onChanged: onRegionChanged,
          readOnly: readOnly,
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          color: _fieldColor,
          child: TextFormField(
            key: Key('$keyPrefix-address'),
            initialValue: address,
            keyboardType: TextInputType.streetAddress,
            readOnly: readOnly,
            style: const TextStyle(color: AppColors.white, fontSize: 16),
            validator: readOnly
                ? null
                : (value) => value == null || value.trim().isEmpty
                      ? 'Enter your address'
                      : null,
            onChanged: onAddressChanged,
            decoration: _fieldDecoration('Address', Icons.location_on_outlined),
          ),
        ),
      ],
    );
  }

  Widget _dropdownField({
    required Key key,
    required String hint,
    required String? value,
    required List<String> options,
    required FormFieldValidator<String> validator,
    required ValueChanged<String?> onChanged,
    required bool readOnly,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      color: _fieldColor,
      child: DropdownButtonFormField<String>(
        key: key,
        initialValue: value,
        isExpanded: true,
        dropdownColor: AppColors.navy,
        icon: const Icon(
          Icons.keyboard_arrow_down,
          color: AppColors.textMuted,
          size: 25,
        ),
        style: const TextStyle(color: AppColors.white, fontSize: 16),
        validator: validator,
        onChanged: readOnly ? null : onChanged,
        decoration: _fieldDecoration(hint, Icons.location_on_outlined),
        items: [
          for (final option in options)
            DropdownMenuItem(value: option, child: Text(option)),
        ],
      ),
    );
  }

  static InputDecoration _fieldDecoration(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 16),
        prefixIcon: Icon(icon, color: AppColors.textMuted, size: 22),
        filled: true,
        fillColor: _fieldColor,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 21),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.accent),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.accent, width: 1.5),
        ),
      );

  static const _fieldColor = Color(0xFF1D3D64);
}
