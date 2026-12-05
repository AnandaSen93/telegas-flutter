class EstatePartnerHomeProvider {
  const EstatePartnerHomeProvider();

  static const estateName = 'Cantonments Gardens';
  static const estateCode = 'TG-EST-001';
  static const estateRegion = 'Greater Accra';
  static const housingUnits = 284;
  static const occupiedUnits = 258;
  static const gasConnected = 246;
  static const activeCustomers = 238;
  static const installedUnits = 22;
  static const notConnectedUnits = 16;

  double get occupancyRate => occupiedUnits / housingUnits;

  String get dateLabel {
    final now = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final day = now.day;
    final suffix = switch (day % 100) {
      11 || 12 || 13 => 'th',
      _ => switch (day % 10) {
        1 => 'st',
        2 => 'nd',
        3 => 'rd',
        _ => 'th',
      },
    };
    return '${weekdays[now.weekday - 1]}, $day$suffix ${months[now.month - 1]}';
  }
}
