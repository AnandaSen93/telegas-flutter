import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import '../../shared/profile/profile_api.dart';
import '../shared/technician_widgets.dart';
import 'technician_profile_options_view.dart';
import 'technician_profile_provider.dart';

import '../../../shared/theme/app_design.dart';

class TechnicianProfileView extends StatefulWidget {
  const TechnicianProfileView({super.key});

  @override
  State<TechnicianProfileView> createState() => _TechnicianProfileViewState();
}

class _TechnicianProfileViewState extends State<TechnicianProfileView> {
  static const _border = Color(0xFFD8E3EC);

  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TechnicianProfileProvider>().hydrateFromSession(
        context.read<AuthSessionProvider>(),
      );
      context.read<TechnicianProfileProvider>().loadProfile(
        context.read<ProfileApi>(),
        context.read<AuthSessionProvider>(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<TechnicianProfileProvider>();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const Key('technician-profile-scroll'),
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
                      color: TechnicianColors.ink,
                      fontFamily: AppTypography.headingFontFamily,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Manage your technician account.',
                    style: TextStyle(
                      color: TechnicianColors.muted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _ProfileSummary(
                    name: profile.name,
                    accountType: profile.accountType,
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
                      color: TechnicianColors.ink,
                      fontFamily: AppTypography.headingFontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text('Personal Details', style: _sectionTitleStyle),
                  const SizedBox(height: 11),
                  _textField(
                    key: const Key('technician-profile-name'),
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
                  _readOnlyField(
                    key: const Key('technician-profile-email'),
                    label: 'Email Address',
                    value: profile.email,
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  _textField(
                    key: const Key('technician-profile-mobile'),
                    initialValue: profile.mobileNumber,
                    label: 'Mobile Number',
                    icon: Icons.phone_iphone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                        value == null ||
                            !RegExp(
                              r'^\+?[0-9\s-]{7,16}$',
                            ).hasMatch(value.trim())
                        ? 'Enter a valid mobile number'
                        : null,
                    onChanged: profile.setMobileNumber,
                  ),
                  _genderDropdown(profile),
                  _dateOfBirthField(profile),
                  const SizedBox(height: 10),
                  const Text('Address Details', style: _sectionTitleStyle),
                  const SizedBox(height: 11),
                  _textField(
                    key: const Key('technician-profile-address'),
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
                    key: const Key('technician-profile-address-line-2'),
                    initialValue: profile.addressLine2,
                    label: 'Address Line 2',
                    icon: Icons.maps_home_work_outlined,
                    keyboardType: TextInputType.streetAddress,
                    validator: (_) => null,
                    onChanged: profile.setAddressLine2,
                  ),
                  _textField(
                    key: const Key('technician-profile-city'),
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
                    key: const Key('technician-profile-region'),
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
                    key: const Key('technician-profile-country'),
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
                    key: const Key('technician-profile-postal-code'),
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
                    key: const Key('technician-profile-landmark'),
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
                      key: const Key('technician-profile-save'),
                      onPressed: profile.isSaving ? null : _saveProfile,
                      style: FilledButton.styleFrom(
                        backgroundColor: TechnicianColors.blue,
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
                  const TechnicianProfileOptionsView(),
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
              key: const Key('technician-profile-image-camera'),
              leading: const Icon(
                Icons.camera_alt_outlined,
                color: TechnicianColors.blue,
              ),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              key: const Key('technician-profile-image-gallery'),
              leading: const Icon(
                Icons.photo_library_outlined,
                color: TechnicianColors.blue,
              ),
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
      context.read<TechnicianProfileProvider>().setProfileImage(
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

  Widget _readOnlyField({
    required Key key,
    required String label,
    required String value,
    required IconData icon,
    required TextInputType keyboardType,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: key,
        initialValue: value,
        keyboardType: keyboardType,
        readOnly: true,
        showCursor: false,
        style: const TextStyle(color: TechnicianColors.muted, fontSize: 15),
        decoration: _fieldDecoration(label, icon),
      ),
    );
  }

  Widget _genderDropdown(TechnicianProfileProvider profile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: const Key('technician-profile-gender'),
        initialValue: profile.gender,
        isExpanded: true,
        style: const TextStyle(color: TechnicianColors.ink, fontSize: 15),
        iconEnabledColor: TechnicianColors.muted,
        decoration: _fieldDecoration('Gender', Icons.transgender).copyWith(
          prefixIcon: Padding(
            padding: const EdgeInsets.all(15.0),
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

  Widget _dateOfBirthField(TechnicianProfileProvider profile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: FormField<DateTime>(
        key: const Key('technician-profile-date-of-birth'),
        initialValue: profile.dateOfBirth,
        builder: (field) => InkWell(
          key: const Key('technician-profile-date-of-birth-select'),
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
                    primary: TechnicianColors.blue,
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: TechnicianColors.ink,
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
              style: const TextStyle(color: TechnicianColors.ink, fontSize: 15),
            ),
          ),
        ),
      ),
    );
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
        style: const TextStyle(color: TechnicianColors.ink, fontSize: 15),
        validator: validator,
        onChanged: onChanged,
        decoration: _fieldDecoration(label, icon),
      ),
    );
  }

  InputDecoration _fieldDecoration(
    String label,
    IconData icon,
  ) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: TechnicianColors.muted, fontSize: 14),
    prefixIcon: Icon(icon, color: TechnicianColors.blue, size: 20),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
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
      borderSide: const BorderSide(color: TechnicianColors.blue, width: 1.5),
    ),
  );

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    await context.read<TechnicianProfileProvider>().saveProfile(
      context.read<ProfileApi>(),
      context.read<AuthSessionProvider>(),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  static const _sectionTitleStyle = TextStyle(
    fontFamily: AppTypography.headingFontFamily,
    color: TechnicianColors.ink,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({
    required this.name,
    required this.accountType,
    required this.email,
    required this.image,
    required this.imageUrl,
    required this.initials,
    required this.onEditImage,
  });

  final String name;
  final String accountType;
  final String email;
  final Uint8List? image;
  final String? imageUrl;
  final String initials;
  final VoidCallback onEditImage;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('technician-profile-summary'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: TechnicianColors.background,
                  backgroundImage: image != null
                      ? MemoryImage(image!)
                      : imageUrl == null
                      ? null
                      : NetworkImage(imageUrl!),
                  child: image == null && imageUrl == null
                      ? Text(
                          initials,
                          style: const TextStyle(
                            color: TechnicianColors.blue,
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
                    color: TechnicianColors.blue,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const Key('technician-profile-photo-edit'),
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
                    color: TechnicianColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  accountType,
                  style: const TextStyle(
                    color: TechnicianColors.muted,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(
                    color: TechnicianColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
