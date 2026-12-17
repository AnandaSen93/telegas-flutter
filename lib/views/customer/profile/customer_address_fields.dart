import 'package:flutter/material.dart';

import '../../../shared/theme/app_design.dart';

class CustomerAddressFields extends StatelessWidget {
  const CustomerAddressFields({
    super.key,
    required this.keyPrefix,
    required this.city,
    required this.region,
    required this.address,
    this.addressLine2 = '',
    this.landmark = '',
    this.postalCode = '',
    this.country = '',
    required this.onCityChanged,
    required this.onRegionChanged,
    required this.onAddressChanged,
    this.onAddressLine2Changed,
    this.onLandmarkChanged,
    this.onPostalCodeChanged,
    this.onCountryChanged,
    this.readOnly = false,
  });

  final String keyPrefix;
  final String? city;
  final String? region;
  final String address;
  final String addressLine2;
  final String landmark;
  final String postalCode;
  final String country;
  final ValueChanged<String?> onCityChanged;
  final ValueChanged<String?> onRegionChanged;
  final ValueChanged<String> onAddressChanged;
  final ValueChanged<String>? onAddressLine2Changed;
  final ValueChanged<String>? onLandmarkChanged;
  final ValueChanged<String>? onPostalCodeChanged;
  final ValueChanged<String>? onCountryChanged;
  final bool readOnly;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
            decoration: _fieldDecoration(
              'Address Line 1',
              Icons.location_on_outlined,
            ),
          ),
        ),
        _textField(
          key: Key('$keyPrefix-address-line-2'),
          hint: 'Address Line 2',
          initialValue: addressLine2,
          icon: Icons.maps_home_work_outlined,
          onChanged: onAddressLine2Changed ?? (_) {},
          readOnly: readOnly,
        ),
        _textField(
          key: Key('$keyPrefix-city'),
          hint: 'City',
          initialValue: city ?? '',
          icon: Icons.location_city_outlined,
          onChanged: (value) => onCityChanged(value),
          readOnly: readOnly,
          validator: readOnly
              ? null
              : (value) => value == null || value.trim().isEmpty
                    ? 'Enter your city'
                    : null,
        ),
        _textField(
          key: Key('$keyPrefix-region'),
          hint: 'State',
          initialValue: region ?? '',
          icon: Icons.map_outlined,
          onChanged: (value) => onRegionChanged(value),
          readOnly: readOnly,
          validator: readOnly
              ? null
              : (value) => value == null || value.trim().isEmpty
                    ? 'Enter your state'
                    : null,
        ),
        _textField(
          key: Key('$keyPrefix-country'),
          hint: 'Country',
          initialValue: country,
          icon: Icons.public_outlined,
          onChanged: onCountryChanged ?? (_) {},
          readOnly: readOnly,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Enter your country'
              : null,
        ),
        _textField(
          key: Key('$keyPrefix-postal-code'),
          hint: 'Postal Code',
          initialValue: postalCode,
          icon: Icons.markunread_mailbox_outlined,
          onChanged: onPostalCodeChanged ?? (_) {},
          readOnly: readOnly,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Enter your postal code'
              : null,
        ),
        _textField(
          key: Key('$keyPrefix-landmark'),
          hint: 'Landmark',
          initialValue: landmark,
          icon: Icons.place_outlined,
          onChanged: onLandmarkChanged ?? (_) {},
          readOnly: readOnly,
        ),
      ],
    );
  }

  Widget _textField({
    required Key key,
    required String hint,
    required String initialValue,
    required IconData icon,
    required ValueChanged<String> onChanged,
    FormFieldValidator<String>? validator,
    bool readOnly = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      color: _fieldColor,
      child: TextFormField(
        key: key,
        initialValue: initialValue,
        readOnly: readOnly,
        keyboardType: hint == 'Postal Code'
            ? TextInputType.text
            : TextInputType.streetAddress,
        style: const TextStyle(color: AppColors.white, fontSize: 16),
        validator: validator,
        onChanged: onChanged,
        decoration: _fieldDecoration(hint, icon),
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
        errorStyle: AppTypography.formError,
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
