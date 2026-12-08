import '../../../shared/network/app_profile_provider.dart';

class TechnicianProfileProvider extends AppProfileProvider {
  static const genders = ['Female', 'Male', 'Non-binary', 'Prefer not to say'];
  static const cities = ['Accra', 'Tema', 'Kumasi'];
  static const regions = [
    'Greater Accra',
    'Ashanti',
    'Central',
    'Eastern',
    'Northern',
  ];

  String get accountType => 'Field Technician';
}
