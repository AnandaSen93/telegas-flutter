import 'package:flutter/foundation.dart';

import 'api_exception.dart';
import 'app_api.dart';
import 'api_client.dart';
import 'api_base_url.dart';
import 'auth_session_provider.dart';

abstract class AppProfileProvider extends ChangeNotifier {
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
  String _profileImageFileName = 'profile.jpg';
  bool _profileImageChanged = false;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  int _revision = 0;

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
  String? get gender => _gender;
  DateTime? get dateOfBirth => _dateOfBirth;
  String? get city => _city;
  String? get region => _region;
  String get address => _address;
  Uint8List? get profileImage => _profileImage;
  String? get avatarUrl => _avatarUrl;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  int get revision => _revision;

  List<String> get genderOptions => [
    'Female',
    'Male',
    'Non-binary',
    'Prefer not to say',
    if (_gender != null &&
        !const [
          'Female',
          'Male',
          'Non-binary',
          'Prefer not to say',
        ].contains(_gender))
      _gender!,
  ];

  void hydrateFromSession(AuthSessionProvider session) {
    final user = session.user;
    if (user == null) return;
    var changed = false;
    if (_name.isEmpty) {
      _name = user.name;
      changed = true;
    }
    if (_email.isEmpty) {
      _email = user.email;
      changed = true;
    }
    if (_mobileNumber.isEmpty) {
      _mobileNumber = user.phone;
      changed = true;
    }
    if (changed) {
      _revision++;
      notifyListeners();
    }
  }

  Future<void> loadProfile(AppApi api, AuthSessionProvider session) async {
    if (_hasLoaded || _isLoading) return;
    final accessToken = session.accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(message: 'Please sign in to load your profile.');
    }

    _isLoading = true;
    notifyListeners();
    try {
      final response = await api.getProfile(accessToken: accessToken);
      final profile = _findProfileMap(response);
      if (profile == null) {
        throw const FormatException(
          'The profile response did not contain account details.',
        );
      }
      _applyProfile(profile);
      _hasLoaded = true;
      await session.updateCoreProfile(name: _name, phone: _mobileNumber);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveProfile(AppApi api, AuthSessionProvider session) async {
    final accessToken = session.accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      throw const ApiException(
        message: 'Please sign in to update your profile.',
      );
    }

    _isSaving = true;
    notifyListeners();
    try {
      final response = await api.updateProfile(
        accessToken: accessToken,
        body: {
          'name': _name.trim(),
          'phone': _mobileNumber.trim(),
          'gender': _gender,
          'date_of_birth': _dateOfBirth == null
              ? null
              : _formatDate(_dateOfBirth!),
        },
        avatarBytes: _profileImageChanged ? _profileImage : null,
        avatarFileName: _profileImageFileName,
      );
      final profile = _findProfileMap(response);
      if (profile != null) {
        _applyProfile(profile);
      }
      _profileImageChanged = false;
      _hasLoaded = true;
      _revision++;
      await session.updateCoreProfile(name: _name, phone: _mobileNumber);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void setName(String value) => _update(() => _name = value);
  void setEmail(String value) => _update(() => _email = value);
  void setMobileNumber(String value) => _update(() => _mobileNumber = value);
  void setGender(String? value) => _update(() => _gender = value);
  void setDateOfBirth(DateTime? value) =>
      _update(() => _dateOfBirth = _dateOnly(value));
  void setCity(String? value) => _update(() => _city = value);
  void setRegion(String? value) => _update(() => _region = value);
  void setAddress(String value) => _update(() => _address = value);
  void setProfileImage(Uint8List image, {String? fileName}) => _update(() {
    _profileImage = image;
    _profileImageFileName = fileName ?? 'profile.jpg';
    _profileImageChanged = true;
  });

  void _applyProfile(JsonMap profile) {
    final name = profile['name'];
    if (name is String) _name = name;
    final email = profile['email'];
    if (email is String) _email = email;
    final phone = profile['phone'];
    if (phone is String) _mobileNumber = phone;
    final gender = profile['gender'];
    if (gender is String) _gender = gender.isEmpty ? null : gender;
    final dateOfBirth = profile['date_of_birth'];
    if (dateOfBirth == null || dateOfBirth == '') {
      _dateOfBirth = null;
    } else if (dateOfBirth is String) {
      final parsedDate = DateTime.tryParse(dateOfBirth);
      if (parsedDate == null) {
        throw const FormatException(
          'The profile response contained an invalid date of birth.',
        );
      }
      _dateOfBirth = parsedDate;
    }
    final city = profile['city'];
    if (city is String) _city = city;
    final region = profile['region'] ?? profile['state'];
    if (region is String) _region = region;
    final address = profile['address'];
    if (address is String) _address = address;
    if (profile.containsKey('avatar')) {
      final avatar = profile['avatar'];
      _avatarUrl = avatar is String && avatar.isNotEmpty
          ? ApiBaseUrl.resolve(avatar).toString()
          : null;
      if (_avatarUrl != null) _profileImage = null;
    }
    _revision++;
  }

  JsonMap? _findProfileMap(Object? value) {
    if (value is! Map) return null;
    final map = Map<String, Object?>.from(value);
    const profileKeys = {
      'name',
      'email',
      'phone',
      'gender',
      'date_of_birth',
      'city',
      'region',
      'state',
      'address',
      'avatar',
    };
    if (map.keys.any(profileKeys.contains)) return map;
    for (final key in const ['data', 'profile', 'user']) {
      final nested = _findProfileMap(map[key]);
      if (nested != null) return nested;
    }
    return null;
  }

  void _update(VoidCallback update) {
    update();
    notifyListeners();
  }

  static DateTime? _dateOnly(DateTime? date) =>
      date == null ? null : DateTime(date.year, date.month, date.day);

  static String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
