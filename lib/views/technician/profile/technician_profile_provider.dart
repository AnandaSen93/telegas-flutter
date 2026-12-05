import 'package:flutter/foundation.dart';

class TechnicianProfileProvider extends ChangeNotifier {
  static const genders = ['Female', 'Male', 'Non-binary', 'Prefer not to say'];
  static const cities = ['Accra', 'Tema', 'Kumasi'];
  static const regions = [
    'Greater Accra',
    'Ashanti',
    'Central',
    'Eastern',
    'Northern',
  ];

  String? _gender = 'Male';
  DateTime? _dateOfBirth = DateTime(1994, 6, 12);
  String? _city = 'Accra';
  String? _region = 'Greater Accra';
  String _address = 'Cantonments Gardens';
  Uint8List? _profileImage;

  String get name => 'Daniel K. Addo';
  String get initials => 'DA';
  String get accountType => 'Field Technician';
  String get email => 'daniel.addo@telegas.com';
  String get mobileNumber => '+233 24 555 0184';
  String? get gender => _gender;
  DateTime? get dateOfBirth => _dateOfBirth;
  String? get city => _city;
  String? get region => _region;
  String get address => _address;
  Uint8List? get profileImage => _profileImage;

  void setGender(String? value) => _update(() => _gender = value);
  void setDateOfBirth(DateTime? value) =>
      _update(() => _dateOfBirth = _dateOnly(value));
  void setCity(String? value) => _update(() => _city = value);
  void setRegion(String? value) => _update(() => _region = value);
  void setAddress(String value) => _update(() => _address = value);
  void setProfileImage(Uint8List image) => _update(() => _profileImage = image);

  void _update(VoidCallback update) {
    update();
    notifyListeners();
  }

  static DateTime? _dateOnly(DateTime? date) =>
      date == null ? null : DateTime(date.year, date.month, date.day);
}
