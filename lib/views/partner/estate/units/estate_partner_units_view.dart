import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../customers/estate_partner_unit_customers_view.dart';
import '../profile/estate_partner_profile_provider.dart';
import 'estate_partner_add_unit_view.dart';
import 'estate_partner_units_provider.dart';

import '../../../../shared/theme/app_design.dart';

class EstatePartnerUnitsView extends StatelessWidget {
  const EstatePartnerUnitsView({super.key});

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _orange = Color(0xFFFF5A12);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EstatePartnerUnitsProvider>();
    final units = provider.units;

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              key: const Key('estate-partner-units-scroll'),
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Estate Partner',
                    style: TextStyle(
                      fontFamily: AppTypography.headingFontFamily,
                      color: _ink,
                      fontFamily: AppTypography.headingFontFamily,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Manage occupancy and gas connection mapping.',
                    style: TextStyle(color: _muted, fontSize: 15),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 48,
                    child: TextField(
                      key: const Key('estate-unit-search'),
                      onChanged: provider.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'Search estates...',
                        hintStyle: const TextStyle(color: _muted, fontSize: 13),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: _muted,
                          size: 21,
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 42,
                          minHeight: 48,
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  if (units.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Text(
                        'No estates match your search.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 14),
                      ),
                    )
                  else
                    for (var index = 0; index < units.length; index++) ...[
                      _HousingUnitCard(
                        unit: units[index],
                        onTap: () => _showUnitActions(context, units[index]),
                        key: Key(
                          'estate-unit-${units[index].unitNumber.replaceAll(' ', '-').toLowerCase()}',
                        ),
                      ),
                      if (index != units.length - 1) const SizedBox(height: 10),
                    ],
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      key: const Key('estate-upload-housing-units'),
                      onPressed: () => _openAddUnit(context),
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text(
                        'Upload Estates',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _openAddUnit(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const EstatePartnerAddUnitView()),
    );
  }

  static Future<void> _showUnitActions(
    BuildContext context,
    EstateHousingUnit unit,
  ) async {
    final action = await showModalBottomSheet<_EstateUnitCardAction>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('estate-unit-action-edit'),
              leading: const Icon(Icons.edit_outlined, color: _orange),
              title: const Text('Edit'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_EstateUnitCardAction.edit),
            ),
            ListTile(
              key: const Key('estate-unit-action-customers'),
              leading: const Icon(Icons.people_outline, color: _orange),
              title: const Text('Customer List'),
              onTap: () => Navigator.of(
                sheetContext,
              ).pop(_EstateUnitCardAction.customerList),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }

    final Widget page;
    if (action == _EstateUnitCardAction.edit) {
      page = EstatePartnerAddUnitView(unit: unit);
    } else {
      final profile = context.read<EstatePartnerProfileProvider>();
      page = EstatePartnerUnitCustomersView(
        unit: unit,
        estateName: profile.estateName,
        estateCode: profile.estateCode,
        estateRegion: profile.estateRegion,
      );
    }

    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _HousingUnitCard extends StatelessWidget {
  const _HousingUnitCard({super.key, required this.unit, required this.onTap});

  final EstateHousingUnit unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, foregroundColor) = switch (unit.status) {
      EstateUnitStatus.occupied => (
        const Color(0xFFFFE0E2),
        const Color(0xFFF06470),
      ),
      EstateUnitStatus.pending => (
        const Color(0xFFFFE9DF),
        const Color(0xFFFF671C),
      ),
      EstateUnitStatus.vacant => (
        const Color(0xFFD8FAFC),
        const Color(0xFF5C9DA6),
      ),
    };

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        key: Key(
          'estate-unit-card-${unit.unitNumber.replaceAll(' ', '-').toLowerCase()}',
        ),
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFF0EAE6)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.apartment_outlined,
                  color: foregroundColor,
                  size: 19,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unit.unitNumber,
                      style: const TextStyle(
                        color: Color(0xFF1F3448),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      unit.resident == null
                          ? unit.description
                          : '${unit.resident}  •  ${unit.description}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF78899A),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: foregroundColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      unit.statusLabel,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _EstateUnitCardAction { edit, customerList }
