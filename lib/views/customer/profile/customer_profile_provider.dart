import 'package:flutter/foundation.dart';

import '../../shared/auth/auth_session_provider.dart';
import '../../shared/profile/profile_api.dart';

class CustomerProfileProvider extends ChangeNotifier {
  static const genders = ['Female', 'Male', 'Non-binary', 'Prefer not to say'];
  static const cities = ['Unknown', 'Accra', 'Tema', 'Kumasi'];
  static const regions = [
    'Greater Accra',
    'Ashanti',
    'Central',
    'Eastern',
    'Northern',
    'Unknown',
  ];

  String _name = '';
  String _email = '';
  String _mobileNumber = '';
  String? _gender;
  DateTime? _dateOfBirth;
  String? _city;
  String? _region;
  String _address = '';
  Uint8List? _profileImage;
  String? _avatarUrl;
  bool _isSaving = false;
  bool _profileImageChanged = false;
  String _profileImageFileName = 'profile.jpg';
  String? _alternatePhone;
  String? _addressLine2;
  String? _landmark;
  String? _postalCode;
  String? _country;
  bool _isLoading = false;
  int _revision = 0;
  int _sessionGeneration = 0;

  String get name => _name;
  String get initials {
    final parts = _name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    if (parts.isEmpty) return 'U';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  String get email => _email;
  String get mobileNumber => _mobileNumber;
  String get alternatePhone => _alternatePhone ?? '';
  String? get gender => _gender;
  DateTime? get dateOfBirth => _dateOfBirth;
  String? get city => _city;
  String? get region => _region;
  String get address => _address;
  String get addressLine2 => _addressLine2 ?? '';
  String get landmark => _landmark ?? '';
  String get postalCode => _postalCode ?? '';
  String get country => _country ?? '';
  Uint8List? get profileImage => _profileImage;
  String? get avatarUrl => _avatarUrl;
  bool get isSaving => _isSaving;
  bool get isLoading => _isLoading;
  int get revision => _revision;
  List<String> get genderOptions => genders;

  void hydrateFromSession(AuthSessionProvider session) {
    final user = session.user;
    if (user == null) return;
    if (_name.isEmpty) _name = user.name;
    if (_email.isEmpty) _email = user.email;
    if (_mobileNumber.isEmpty) _mobileNumber = user.phone;
    _revision++;
    notifyListeners();
  }

  Future<void> loadProfile(ProfileApi api, AuthSessionProvider session) async {
    final accessToken = session.accessToken;
    if (accessToken == null || accessToken.trim().isEmpty || _isLoading) {
      return;
    }
    final sessionGeneration = _sessionGeneration;
    _isLoading = true;
    notifyListeners();
    try {
      final response = await api.getProfile(accessToken: accessToken);
      if (sessionGeneration == _sessionGeneration) {
        _applyProfile(response.data);
      }
    } finally {
      if (sessionGeneration == _sessionGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void _applyProfile(ProfileData profile) {
    _name = profile.name;
    _email = profile.email;
    _mobileNumber = profile.phone;
    _gender = profile.gender;
    _dateOfBirth = profile.dateOfBirth == null
        ? null
        : DateTime.tryParse(profile.dateOfBirth!);
    _avatarUrl = profile.avatarUrl;
    _alternatePhone = profile.alternatePhone;
    if (profile.addresses.isNotEmpty) {
      final address = profile.addresses.firstWhere(
        (item) => item.isDefault,
        orElse: () => profile.addresses.first,
      );
      _address = address.addressLine1;
      _city = address.city;
      _region = address.stateRegion;
      _addressLine2 = address.addressLine2;
      _landmark = address.landmark;
      _postalCode = address.postalCode;
      _country = address.country;
    }
    _revision++;
    notifyListeners();
  }

  Future<void> saveProfile(ProfileApi api, AuthSessionProvider session) async {
    final accessToken = session.accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const AuthSessionStorageException(
        'Please sign in to update your profile.',
      );
    }
    final sessionGeneration = _sessionGeneration;
    _isSaving = true;
    notifyListeners();
    try {
      final response = await api.updateProfile(
        accessToken: accessToken,
        name: _name.trim(),
        phone: _mobileNumber.trim(),
        alternatePhone: _alternatePhone,
        gender: _gender,
        dateOfBirth: _dateOfBirth == null
            ? null
            : '${_dateOfBirth!.year.toString().padLeft(4, '0')}-${_dateOfBirth!.month.toString().padLeft(2, '0')}-${_dateOfBirth!.day.toString().padLeft(2, '0')}',
        addressType: 'RESIDENTIAL',
        addressLine1: _address.trim(),
        addressLine2: _addressLine2,
        landmark: _landmark,
        city: _city,
        stateRegion: _region,
        postalCode: _postalCode,
        country: _country,
        removeAvatar: false,
        avatarBytes: _profileImageChanged ? _profileImage : null,
        avatarFileName: _profileImageFileName,
      );
      final returnedData = response['data'];
      if (sessionGeneration == _sessionGeneration && returnedData is Map) {
        _applyProfile(
          ProfileData.fromJson(Map<String, Object?>.from(returnedData)),
        );
      }
      if (sessionGeneration == _sessionGeneration) {
        _profileImageChanged = false;
        await session.updateCoreProfile(
          name: _name.trim(),
          phone: _mobileNumber.trim(),
        );
        _revision++;
      }
    } finally {
      if (sessionGeneration == _sessionGeneration) {
        _isSaving = false;
        notifyListeners();
      }
    }
  }

  void clearSessionData() {
    _sessionGeneration++;
    _name = '';
    _email = '';
    _mobileNumber = '';
    _gender = null;
    _dateOfBirth = null;
    _city = null;
    _region = null;
    _address = '';
    _profileImage = null;
    _avatarUrl = null;
    _isSaving = false;
    _profileImageChanged = false;
    _profileImageFileName = 'profile.jpg';
    _alternatePhone = null;
    _addressLine2 = null;
    _landmark = null;
    _postalCode = null;
    _country = null;
    _isLoading = false;
    _revision++;
    notifyListeners();
  }

  void setName(String value) => _update(() => _name = value);
  void setEmail(String value) => _update(() => _email = value);
  void setMobileNumber(String value) => _update(() => _mobileNumber = value);
  void setGender(String? value) => _update(() => _gender = value);
  void setDateOfBirth(DateTime? value) => _update(() => _dateOfBirth = value);
  void setCity(String? value) => _update(() => _city = value);
  void setRegion(String? value) => _update(() => _region = value);
  void setAddress(String value) => _update(() => _address = value);
  void setAlternatePhone(String value) =>
      _update(() => _alternatePhone = value);
  void setAddressLine2(String value) => _update(() => _addressLine2 = value);
  void setLandmark(String value) => _update(() => _landmark = value);
  void setPostalCode(String value) => _update(() => _postalCode = value);
  void setCountry(String value) => _update(() => _country = value);
  void setProfileImage(Uint8List image, {String? fileName}) {
    _profileImage = image;
    _profileImageChanged = true;
    _profileImageFileName = fileName ?? 'profile.jpg';
    _avatarUrl = null;
    notifyListeners();
  }

  void _update(VoidCallback update) {
    update();
    notifyListeners();
  }
}
