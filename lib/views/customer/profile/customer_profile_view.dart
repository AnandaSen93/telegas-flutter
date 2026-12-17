import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../shared/auth/auth_session_actions.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../../shared/profile/profile_api.dart';
import '../../../shared/theme/app_design.dart';
import 'customer_address_fields.dart';
import 'customer_profile_provider.dart';

class CustomerProfileView extends StatefulWidget {
  const CustomerProfileView({super.key});

  @override
  State<CustomerProfileView> createState() => _CustomerProfileViewState();
}

class _CustomerProfileViewState extends State<CustomerProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CustomerProfileProvider>().hydrateFromSession(
        context.read<AuthSessionProvider>(),
      );
      context.read<CustomerProfileProvider>().loadProfile(
        context.read<ProfileApi>(),
        context.read<AuthSessionProvider>(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProfileProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.maxContentWidth,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              key: ValueKey(provider.revision),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Customer Profile',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFontFamily,
                    color: AppColors.white,
                    fontFamily: AppTypography.headingFontFamily,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Manage your profile in one place.',
                  style: AppTypography.description,
                ),
                const SizedBox(height: 26),
                _ProfileSummary(
                  name: provider.name,
                  email: provider.email,
                  image: provider.profileImage,
                  imageUrl: provider.avatarUrl,
                  onEdit: () => _showImageSourceOptions(provider),
                ),
                const SizedBox(height: 34),
                const Text(
                  'Edit Your Profile',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFontFamily,
                    color: AppColors.white,
                    fontFamily: AppTypography.headingFontFamily,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Personal Details', style: _sectionTitleStyle),
                const SizedBox(height: 14),
                _textField(
                  key: const Key('profile-name'),
                  initialValue: provider.name,
                  hint: 'Full Name',
                  icon: Icons.person_outline,
                  keyboardType: TextInputType.name,
                  validator: (value) => value == null || value.trim().length < 2
                      ? 'Enter your name'
                      : null,
                  onChanged: provider.setName,
                ),
                _textField(
                  key: const Key('profile-email'),
                  initialValue: provider.email,
                  hint: 'Email Address',
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                  onChanged: (_) {},
                  readOnly: true,
                ),
                _textField(
                  key: const Key('profile-mobile'),
                  initialValue: provider.mobileNumber,
                  hint: 'Mobile Number',
                  icon: Icons.phone_iphone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _validateMobileNumber,
                  onChanged: provider.setMobileNumber,
                ),
                _textField(
                  key: const Key('profile-alternate-phone'),
                  initialValue: provider.alternatePhone,
                  hint: 'Alternate Phone',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    if (!RegExp(
                      r'^\+?[0-9\s()-]{7,16}$',
                    ).hasMatch(value.trim())) {
                      return 'Enter a valid alternate phone';
                    }
                    return null;
                  },
                  onChanged: provider.setAlternatePhone,
                ),
                _genderDropdownField(provider),
                _dateOfBirthField(provider),
                const SizedBox(height: 24),
                const Text('Address Details', style: _sectionTitleStyle),
                const SizedBox(height: 14),
                CustomerAddressFields(
                  keyPrefix: 'profile',
                  city: provider.city,
                  region: provider.region,
                  address: provider.address,
                  addressLine2: provider.addressLine2,
                  landmark: provider.landmark,
                  postalCode: provider.postalCode,
                  country: provider.country,
                  onCityChanged: provider.setCity,
                  onRegionChanged: provider.setRegion,
                  onAddressChanged: provider.setAddress,
                  onAddressLine2Changed: provider.setAddressLine2,
                  onLandmarkChanged: provider.setLandmark,
                  onPostalCodeChanged: provider.setPostalCode,
                  onCountryChanged: provider.setCountry,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 58,
                  child: FilledButton(
                    key: const Key('profile-save'),
                    onPressed: provider.isSaving ? null : _saveProfile,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          provider.isSaving ? 'Saving...' : 'Save Changes',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward, size: 19),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _LogoutTile(onTap: _confirmLogout),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showImageSourceOptions(CustomerProfileProvider provider) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.navy,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('profile-image-camera'),
              leading: const Icon(
                Icons.camera_alt_outlined,
                color: AppColors.white,
              ),
              title: const Text(
                'Camera',
                style: TextStyle(color: AppColors.white),
              ),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              key: const Key('profile-image-gallery'),
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColors.white,
              ),
              title: const Text(
                'Gallery',
                style: TextStyle(color: AppColors.white),
              ),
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
      provider.setProfileImage(imageBytes, fileName: pickedImage.name);
    } on PlatformException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(
        error.message ?? 'Could not access the selected image source.',
      );
    }
  }

  Widget _textField({
    required Key key,
    required String initialValue,
    required String hint,
    required IconData icon,
    required TextInputType keyboardType,
    required FormFieldValidator<String> validator,
    required ValueChanged<String> onChanged,
    bool readOnly = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      color: _fieldColor,
      child: TextFormField(
        key: key,
        initialValue: initialValue,
        keyboardType: keyboardType,
        readOnly: readOnly,
        style: const TextStyle(color: AppColors.white, fontSize: 16),
        validator: validator,
        onChanged: onChanged,
        decoration: _fieldDecoration(hint, icon),
      ),
    );
  }

  Widget _genderDropdownField(CustomerProfileProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        key: const Key('profile-gender'),
        initialValue: provider.gender,
        isExpanded: true,
        dropdownColor: AppColors.navy,
        style: _fieldTextStyle,
        iconEnabledColor: AppColors.textMuted,
        decoration: InputDecoration(
          hintText: 'Gender',
          hintStyle: AppTypography.description,
          prefixIcon: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Image.asset(
              'assets/images/gender_icon.png',
              fit: BoxFit.contain,
            ),
          ),
          filled: true,
          fillColor: AppColors.navy.withValues(alpha: 0.5),
          errorStyle: AppTypography.formError,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 15,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFFFB4AB)),
          ),
          focusedErrorBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFFFB4AB)),
          ),
        ),
        items: [
          for (final gender in provider.genderOptions)
            DropdownMenuItem(value: gender, child: Text(gender)),
        ],
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Select your gender' : null,
        onChanged: provider.setGender,
      ),
    );
  }

  Widget _dateOfBirthField(CustomerProfileProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      color: _fieldColor,
      child: FormField<DateTime>(
        key: const Key('profile-date-of-birth'),
        initialValue: provider.dateOfBirth,
        validator: (value) =>
            value == null ? 'Select your date of birth' : null,
        builder: (field) => InkWell(
          onTap: () async {
            final today = DateTime.now();
            final lastDate = DateTime(today.year, today.month, today.day);
            final currentDate = field.value;
            final initialDate =
                currentDate == null || currentDate.isAfter(lastDate)
                ? DateTime(today.year - 25, today.month, today.day)
                : currentDate;
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: initialDate,
              firstDate: DateTime(1900),
              lastDate: lastDate,
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                    primary: AppColors.accent,
                    onPrimary: AppColors.white,
                    surface: AppColors.white,
                    onSurface: AppColors.navy,
                  ),
                ),
                child: child!,
              ),
            );
            if (selectedDate != null && context.mounted) {
              field.didChange(selectedDate);
              provider.setDateOfBirth(selectedDate);
            }
          },
          child: InputDecorator(
            decoration: _fieldDecoration(
              'Date of Birth',
              Icons.calendar_month_outlined,
            ).copyWith(errorText: field.errorText),
            child: Text(
              field.value == null ? '' : _formatDate(field.value!),
              style: const TextStyle(color: AppColors.white, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) =>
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

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    await context.read<CustomerProfileProvider>().saveProfile(
      context.read<ProfileApi>(),
      context.read<AuthSessionProvider>(),
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Log out?',
          style: TextStyle(
            fontFamily: AppTypography.headingFontFamily,
            color: AppColors.white,
            fontFamily: AppTypography.headingFontFamily,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'Are you sure you want to log out of your TeleGas account? '
          'You will need to sign in again to continue.',
          style: AppTypography.description,
        ),
        actions: [
          TextButton(
            key: const Key('profile-logout-no'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'No',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          FilledButton(
            key: const Key('profile-logout-yes'),
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.white,
            ),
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

  static const _fieldColor = Color(0xFF1D3D64);
  static const _fieldTextStyle = TextStyle(
    fontFamily: AppTypography.fontFamily,
    color: AppColors.white,
    fontSize: 16,
  );
  static const _sectionTitleStyle = TextStyle(
    fontFamily: AppTypography.bodyFontFamily,
    color: AppColors.white,
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({
    required this.name,
    required this.email,
    required this.image,
    required this.imageUrl,
    required this.onEdit,
  });

  final String name;
  final String email;
  final Uint8List? image;
  final String? imageUrl;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 112,
          height: 126,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 112,
                height: 118,
                color: AppColors.white,
                alignment: Alignment.center,
                child: image != null
                    ? Image.memory(
                        image!,
                        fit: BoxFit.cover,
                        width: 112,
                        height: 118,
                      )
                    : imageUrl != null
                    ? Image.network(
                        imageUrl!,
                        fit: BoxFit.cover,
                        width: 112,
                        height: 118,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.person_outline,
                          color: AppColors.mediumBlue,
                          size: 84,
                        ),
                      )
                    : const Icon(
                        Icons.person_outline,
                        color: AppColors.mediumBlue,
                        size: 84,
                      ),
              ),
              Positioned(
                bottom: 0,
                right: 40,
                child: Material(
                  color: AppColors.brightBlue,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const Key('profile-photo-edit'),
                    customBorder: const CircleBorder(),
                    onTap: onEdit,
                    child: const Padding(
                      padding: EdgeInsets.all(9),
                      child: Icon(
                        Icons.edit_outlined,
                        color: AppColors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                email,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LogoutTile extends StatelessWidget {
  const _LogoutTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mediumBlue,
      child: InkWell(
        key: const Key('profile-logout'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                color: AppColors.white,
                child: const Icon(
                  Icons.logout,
                  color: AppColors.brightBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Logout',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'End your current session safely',
                      style: AppTypography.cardDescription,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.white, size: 25),
            ],
          ),
        ),
      ),
    );
  }
}
