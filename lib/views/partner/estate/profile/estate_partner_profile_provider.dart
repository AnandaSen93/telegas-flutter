import 'package:flutter/foundation.dart';

class EstatePartnerProfileProvider extends ChangeNotifier {
  static const genders = ['Female', 'Male', 'Non-binary', 'Prefer not to say'];
  static const cities = ['Accra', 'Tema', 'Kumasi'];
  static const regions = [
    'Greater Accra',
    'Ashanti',
    'Central',
    'Eastern',
    'Northern',
  ];

  String _email = '';
  String _mobileNumber = '';
  String? _gender;
  DateTime? _dateOfBirth;
  String? _city;
  String? _region;
  String _address = '';
  Uint8List? _profileImage;

  String get name => 'Jenny Mensah';
  String get initials => 'JM';
  String get accountType => 'Estate Partner';
  String get estateName => 'Cantonments Gardens';
  String get estateCode => 'TG-EST-001';
  String get estateRegion => 'Greater Accra';
  String get email => _email;
  String get mobileNumber => _mobileNumber;
  String? get gender => _gender;
  DateTime? get dateOfBirth => _dateOfBirth;
  String? get city => _city;
  String? get region => _region;
  String get address => _address;
  Uint8List? get profileImage => _profileImage;

  void setEmail(String value) => _update(() => _email = value);
  void setMobileNumber(String value) => _update(() => _mobileNumber = value);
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
