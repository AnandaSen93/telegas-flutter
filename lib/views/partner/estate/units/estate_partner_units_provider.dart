import 'package:flutter/foundation.dart';

enum EstateUnitStatus { occupied, pending, vacant }

class EstateHousingUnit {
  const EstateHousingUnit({
    required this.unitNumber,
    required this.description,
    required this.status,
    this.resident,
  });

  final String unitNumber;
  final String description;
  final String? resident;
  final EstateUnitStatus status;

  String get statusLabel => switch (status) {
    EstateUnitStatus.occupied => 'Occupied',
    EstateUnitStatus.pending => 'Pending',
    EstateUnitStatus.vacant => 'Vacant',
  };
}

class EstatePartnerUnitsProvider extends ChangeNotifier {
  String _searchQuery = '';

  String get searchQuery => _searchQuery;

  List<EstateHousingUnit> get units {
    const allUnits = [
      EstateHousingUnit(
        unitNumber: 'Estate B14',
        resident: 'Ama Mensah',
        description: 'LPG Connected',
        status: EstateUnitStatus.occupied,
      ),
      EstateHousingUnit(
        unitNumber: 'Estate C08',
        resident: 'Kwame Boateng',
        description: 'LPG Connected',
        status: EstateUnitStatus.occupied,
      ),
      EstateHousingUnit(
        unitNumber: 'Estate D22',
        description: 'Customer mapping required',
        status: EstateUnitStatus.pending,
      ),
      EstateHousingUnit(
        unitNumber: 'Estate A04',
        description: 'Vacant estate',
        status: EstateUnitStatus.vacant,
      ),
      EstateHousingUnit(
        unitNumber: 'Estate B05',
        description: 'Vacant estate',
        status: EstateUnitStatus.vacant,
      ),
    ];
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return allUnits;
    }

    return allUnits
        .where(
          (unit) =>
              unit.unitNumber.toLowerCase().contains(query) ||
              (unit.resident?.toLowerCase().contains(query) ?? false) ||
              unit.description.toLowerCase().contains(query) ||
              unit.statusLabel.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) {
      return;
    }
    _searchQuery = value;
    notifyListeners();
  }
}
