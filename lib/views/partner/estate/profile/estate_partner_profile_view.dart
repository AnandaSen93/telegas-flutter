import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_actions.dart';
import '../../../shared/auth/auth_session_provider.dart';
import '../../../shared/profile/profile_api.dart';
import 'estate_partner_profile_options_view.dart';
import 'estate_partner_profile_provider.dart';

import '../../../../shared/theme/app_design.dart';

class EstatePartnerProfileView extends StatefulWidget {
  const EstatePartnerProfileView({super.key});

  @override
  State<EstatePartnerProfileView> createState() =>
      _EstatePartnerProfileViewState();
}

class _EstatePartnerProfileViewState extends State<EstatePartnerProfileView> {
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _orange = Color(0xFFFF5A12);
  static const _border = Color(0xFFE9DAD2);

  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EstatePartnerProfileProvider>().hydrateFromSession(
        context.read<AuthSessionProvider>(),
      );
      context.read<EstatePartnerProfileProvider>().loadProfile(
        context.read<ProfileApi>(),
        context.read<AuthSessionProvider>(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<EstatePartnerProfileProvider>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: Column(
                key: ValueKey(profile.revision),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Profile',
                    style: TextStyle(
                      fontFamily: AppTypography.headingFontFamily,
                      color: _ink,
                      fontFamily: AppTypography.headingFontFamily,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Manage your estate partner account.',
                    style: TextStyle(color: _muted, fontSize: 14),
                  ),
                  const SizedBox(height: 18),
                  _ProfileSummary(
                    name: profile.name,
                    accountType: profile.accountType,
                    estateName: profile.estateName,
                    estateCode: profile.estateCode,
                    email: profile.email,
                    image: profile.profileImage,
                    imageUrl: profile.avatarUrl,
                    initials: profile.initials,
                    onEditImage: _showImageSourceOptions,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Edit Your Profile',
                    style: TextStyle(
                      fontFamily: AppTypography.headingFontFamily,
                      color: _ink,
                      fontFamily: AppTypography.headingFontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text('Personal Details', style: _sectionTitleStyle),
                  const SizedBox(height: 11),
                  _textField(
                    key: const Key('estate-profile-name'),
                    initialValue: profile.name,
                    label: 'Full Name',
                    icon: Icons.person_outline,
                    keyboardType: TextInputType.name,
                    validator: (value) =>
                        value == null || value.trim().length < 2
                        ? 'Enter your name'
                        : null,
                    onChanged: profile.setName,
                  ),
                  _textField(
                    key: const Key('estate-profile-email'),
                    initialValue: profile.email,
                    label: 'Email Address',
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                    onChanged: (_) {},
                    readOnly: true,
                  ),
                  _textField(
                    key: const Key('estate-profile-mobile'),
                    initialValue: profile.mobileNumber,
                    label: 'Mobile Number',
                    icon: Icons.phone_iphone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: _validateMobileNumber,
                    onChanged: profile.setMobileNumber,
                  ),
                  _genderDropdown(profile),
                  _dateOfBirthField(profile),
                  const SizedBox(height: 10),
                  const Text('Address Details', style: _sectionTitleStyle),
                  const SizedBox(height: 11),
                  _textField(
                    key: const Key('estate-profile-address'),
                    initialValue: profile.address,
                    label: 'Address Line 1',
                    icon: Icons.location_on_outlined,
                    keyboardType: TextInputType.streetAddress,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter address line 1'
                        : null,
                    onChanged: profile.setAddress,
                  ),
                  _textField(
                    key: const Key('estate-profile-address-line-2'),
                    initialValue: profile.addressLine2,
                    label: 'Address Line 2',
                    icon: Icons.maps_home_work_outlined,
                    keyboardType: TextInputType.streetAddress,
                    validator: (_) => null,
                    onChanged: profile.setAddressLine2,
                  ),
                  _textField(
                    key: const Key('estate-profile-city'),
                    initialValue: profile.city ?? '',
                    label: 'City',
                    icon: Icons.location_city_outlined,
                    keyboardType: TextInputType.streetAddress,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter city'
                        : null,
                    onChanged: (value) => profile.setCity(value),
                  ),
                  _textField(
                    key: const Key('estate-profile-region'),
                    initialValue: profile.region ?? '',
                    label: 'State',
                    icon: Icons.map_outlined,
                    keyboardType: TextInputType.streetAddress,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter state'
                        : null,
                    onChanged: (value) => profile.setRegion(value),
                  ),
                  _textField(
                    key: const Key('estate-profile-country'),
                    initialValue: profile.country,
                    label: 'Country',
                    icon: Icons.public_outlined,
                    keyboardType: TextInputType.text,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter country'
                        : null,
                    onChanged: profile.setCountry,
                  ),
                  _textField(
                    key: const Key('estate-profile-postal-code'),
                    initialValue: profile.postalCode,
                    label: 'Postal Code',
                    icon: Icons.markunread_mailbox_outlined,
                    keyboardType: TextInputType.text,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter postal code'
                        : null,
                    onChanged: profile.setPostalCode,
                  ),
                  _textField(
                    key: const Key('estate-profile-landmark'),
                    initialValue: profile.landmark,
                    label: 'Landmark',
                    icon: Icons.place_outlined,
                    keyboardType: TextInputType.streetAddress,
                    validator: (_) => null,
                    onChanged: profile.setLandmark,
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      key: const Key('estate-profile-save'),
                      onPressed: profile.isSaving ? null : _saveProfile,
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        profile.isSaving ? 'Saving...' : 'Save Changes',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const EstatePartnerProfileOptionsView(),
                  const SizedBox(height: 14),
                  _LogoutTile(onTap: _confirmLogout),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showImageSourceOptions() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('estate-profile-image-camera'),
              leading: const Icon(Icons.camera_alt_outlined, color: _orange),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              key: const Key('estate-profile-image-gallery'),
              leading: const Icon(Icons.photo_library_outlined, color: _orange),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) {
      return;
    }

    try {
      final pickedImage = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (!mounted || pickedImage == null) {
        return;
      }

      final imageBytes = await pickedImage.readAsBytes();
      if (!mounted) {
        return;
      }
      context.read<EstatePartnerProfileProvider>().setProfileImage(
        imageBytes,
        fileName: pickedImage.name,
      );
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          error.message ?? 'Could not access the selected image source.',
        );
      }
    }
  }

  Widget _textField({
    required Key key,
    required String initialValue,
    required String label,
    required IconData icon,
    required TextInputType keyboardType,
    required FormFieldValidator<String> validator,
    required ValueChanged<String> onChanged,
    bool readOnly = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: key,
        initialValue: initialValue,
        keyboardType: keyboardType,
        readOnly: readOnly,
        style: const TextStyle(color: _ink, fontSize: 15),
        validator: validator,
        onChanged: onChanged,
        decoration: _fieldDecoration(label, icon),
      ),
    );
  }

  Widget _genderDropdown(EstatePartnerProfileProvider profile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: const Key('estate-profile-gender'),
        initialValue: profile.gender,
        isExpanded: true,
        style: const TextStyle(color: _ink, fontSize: 15),
        iconEnabledColor: _muted,
        decoration: _fieldDecoration('Gender', Icons.transgender).copyWith(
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
        items: [
          for (final gender in profile.genderOptions)
            DropdownMenuItem(value: gender, child: Text(gender)),
        ],
        onChanged: profile.setGender,
      ),
    );
  }

  Widget _dateOfBirthField(EstatePartnerProfileProvider profile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: FormField<DateTime>(
        key: const Key('estate-profile-date-of-birth'),
        initialValue: profile.dateOfBirth,
        builder: (field) => InkWell(
          onTap: () async {
            final today = DateTime.now();
            final lastDate = DateTime(today.year, today.month, today.day);
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: field.value ?? DateTime(today.year - 25),
              firstDate: DateTime(1900),
              lastDate: lastDate,
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                    primary: _orange,
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: _ink,
                  ),
                ),
                child: child!,
              ),
            );
            if (selectedDate != null && mounted) {
              field.didChange(selectedDate);
              profile.setDateOfBirth(selectedDate);
            }
          },
          child: InputDecorator(
            decoration: _fieldDecoration(
              'Date of Birth',
              Icons.calendar_month_outlined,
            ).copyWith(errorText: field.errorText),
            child: Text(
              field.value == null ? '' : _formatDate(field.value!),
              style: const TextStyle(color: _ink, fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _muted, fontSize: 14),
        prefixIcon: Icon(icon, color: _orange, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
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
          borderSide: const BorderSide(color: _orange, width: 1.5),
        ),
      );

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    await context.read<EstatePartnerProfileProvider>().saveProfile(
      context.read<ProfileApi>(),
      context.read<AuthSessionProvider>(),
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Log out?', style: TextStyle(color: _ink)),
        content: const Text(
          'Are you sure you want to log out of your TeleGas account? '
          'You will need to sign in again to continue.',
          style: TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            key: const Key('estate-profile-logout-no'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            key: const Key('estate-profile-logout-yes'),
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: _orange),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (!mounted || shouldLogout != true) {
      return;
    }
    await logoutToLogin(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? _validateMobileNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    if (!RegExp(r'^\+?[0-9\s-]{7,16}$').hasMatch(value.trim())) {
      return 'Enter a valid mobile number';
    }
    return null;
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  static const _sectionTitleStyle = TextStyle(
    fontFamily: AppTypography.headingFontFamily,
    color: _ink,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({
    required this.name,
    required this.accountType,
    required this.estateName,
    required this.estateCode,
    required this.email,
    required this.image,
    required this.imageUrl,
    required this.initials,
    required this.onEditImage,
  });

  final String name;
  final String accountType;
  final String estateName;
  final String estateCode;
  final String email;
  final Uint8List? image;
  final String? imageUrl;
  final String initials;
  final VoidCallback onEditImage;

  @override
  Widget build(BuildContext context) {
    final profileImage = image;
    return Container(
      key: const Key('estate-profile-summary'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: const Color(0xFFFFE3D5),
                      backgroundImage: profileImage != null
                          ? MemoryImage(profileImage)
                          : imageUrl == null
                          ? null
                          : NetworkImage(imageUrl!),
                      child: profileImage == null && imageUrl == null
                          ? Text(
                              initials,
                              style: const TextStyle(
                                color: Color(0xFFFF5A12),
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Material(
                        color: const Color(0xFFFF5A12),
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const Key('estate-profile-photo-edit'),
                          customBorder: const CircleBorder(),
                          onTap: onEditImage,
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.edit_outlined,
                              color: Colors.white,
                              size: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Color(0xFF1F3448),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      accountType,
                      style: const TextStyle(
                        color: Color(0xFF78899A),
                        fontSize: 14,
                      ),
                    ),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Color(0xFF78899A),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28, color: Color(0xFFE9DAD2)),
          Row(
            children: [
              const Icon(
                Icons.apartment_outlined,
                color: Color(0xFFFF5A12),
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  estateName,
                  style: const TextStyle(
                    color: Color(0xFF1F3448),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                estateCode,
                style: const TextStyle(
                  color: Color(0xFFFF5A12),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: const Key('estate-profile-logout'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE3D5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.logout, color: Color(0xFFFF5A12)),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Logout',
                      style: TextStyle(
                        color: Color(0xFF1F3448),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'End your current session safely.',
                      style: TextStyle(color: Color(0xFF78899A), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF78899A),
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
