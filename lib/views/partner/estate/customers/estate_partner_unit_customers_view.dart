import 'package:flutter/material.dart';

import '../units/estate_partner_units_provider.dart';
import 'estate_partner_add_customer_view.dart';
import 'estate_partner_unit_customer_card.dart';

import '../../../../shared/theme/app_design.dart';

class EstatePartnerUnitCustomersView extends StatelessWidget {
  const EstatePartnerUnitCustomersView({
    super.key,
    required this.unit,
    required this.estateName,
    required this.estateCode,
    required this.estateRegion,
  });

  final EstateHousingUnit unit;
  final String estateName;
  final String estateCode;
  final String estateRegion;

  static const _background = Color(0xFFFFF4EE);
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _orange = Color(0xFFFF5A12);

  @override
  Widget build(BuildContext context) {
    final hasCustomer = unit.resident?.isNotEmpty ?? false;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 18, 12),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const Key('estate-unit-customers-back'),
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: _ink,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estate Customers',
                          style: TextStyle(
                            color: _ink,
                            fontFamily: AppTypography.headingFontFamily,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${unit.unitNumber} · ${unit.statusLabel}',
                          style: const TextStyle(color: _muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: hasCustomer
                  ? ListView(
                      key: const Key('estate-unit-customers-list'),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      children: [
                        EstatePartnerUnitCustomerCard(
                          customerName: unit.resident!,
                          unitNumber: unit.unitNumber,
                          status: unit.statusLabel,
                          onTap: () => _editCustomer(context),
                        ),
                      ],
                    )
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.people_outline,
                              color: _orange,
                              size: 44,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No customers assigned',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'No customer is currently assigned to ${unit.unitNumber}.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _editCustomer(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EstatePartnerAddCustomerView(
          estateName: estateName,
          estateCode: estateCode,
          estateRegion: estateRegion,
          customerName: unit.resident,
          assignedUnit: unit.unitNumber,
        ),
      ),
    );
  }
}
