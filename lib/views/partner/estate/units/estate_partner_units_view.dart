import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_provider.dart';
import '../customers/estate_partner_unit_customers_view.dart';
import '../profile/estate_partner_profile_provider.dart';
import 'estate_partner_add_unit_view.dart';
import 'estate_partner_estates_api.dart';
import 'estate_partner_units_provider.dart';

class EstatePartnerUnitsView extends StatefulWidget {
  const EstatePartnerUnitsView({super.key});

  @override
  State<EstatePartnerUnitsView> createState() => _EstatePartnerUnitsViewState();
}

class _EstatePartnerUnitsViewState extends State<EstatePartnerUnitsView> {
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _orange = Color(0xFFFF5A12);
  final _scrollController = ScrollController();
  var _loadStarted = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadPage(1, forceReload: true);
    });
  }

  void _loadPage(int page, {bool forceReload = false}) {
    if (page != context.read<EstatePartnerUnitsProvider>().page &&
        _scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        ),
      );
    }
    unawaited(
      context.read<EstatePartnerUnitsProvider>().loadPage(
        context.read<EstatePartnerEstatesApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
        page: page,
        forceReload: forceReload,
      ),
    );
  }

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
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Estate Partner',
                    style: TextStyle(
                      fontFamily: AppTypography.headingFontFamily,
                      color: _ink,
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
                  if (!provider.hasLoaded && provider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(
                          key: Key('estate-units-loading'),
                        ),
                      ),
                    )
                  else if (!provider.hasLoaded && provider.error != null)
                    _UnitsMessage(
                      message: provider.error!,
                      actionLabel: 'Try again',
                      onRetry: () => _loadPage(1, forceReload: true),
                    )
                  else if (units.isEmpty)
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
                  if (provider.hasLoaded && provider.totalPages > 1)
                    _PaginationControls(
                      page: provider.page,
                      totalPages: provider.totalPages,
                      isLoading: provider.isLoading,
                      onPrevious: provider.canGoToPreviousPage
                          ? () => _loadPage(provider.page - 1)
                          : null,
                      onNext: provider.canGoToNextPage
                          ? () => _loadPage(provider.page + 1)
                          : null,
                    ),
                  if (provider.hasLoaded && provider.error != null)
                    _UnitsMessage(
                      message: provider.error!,
                      actionLabel: 'Retry',
                      onRetry: () =>
                          _loadPage(provider.requestedPage, forceReload: true),
                    ),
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

  void _openAddUnit(BuildContext context) {
    final provider = context.read<EstatePartnerUnitsProvider>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: const EstatePartnerAddUnitView(),
        ),
      ),
    );
  }

  Future<void> _showUnitActions(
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
            if (unit.customerCount == 0)
              ListTile(
                key: const Key('estate-unit-action-delete'),
                leading: const Icon(Icons.delete_outline, color: _orange),
                title: const Text('Delete Estate'),
                onTap: () => Navigator.of(
                  sheetContext,
                ).pop(_EstateUnitCardAction.deleteEstate),
              )
            else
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
    if (action == _EstateUnitCardAction.deleteEstate) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Estate deletion is not connected yet.'),
          ),
        );
      return;
    }

    final Widget page;
    if (action == _EstateUnitCardAction.edit) {
      page = ChangeNotifierProvider.value(
        value: context.read<EstatePartnerUnitsProvider>(),
        child: EstatePartnerAddUnitView(unit: unit),
      );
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

class _UnitsMessage extends StatelessWidget {
  const _UnitsMessage({
    required this.message,
    required this.actionLabel,
    required this.onRetry,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF78899A), fontSize: 13),
          ),
          const SizedBox(height: 6),
          TextButton(onPressed: onRetry, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.page,
    required this.totalPages,
    required this.isLoading,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int totalPages;
  final bool isLoading;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            key: const Key('estate-units-previous-page'),
            onPressed: isLoading ? null : onPrevious,
            tooltip: 'Previous page',
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            'Page $page of $totalPages',
            key: const Key('estate-units-page-indicator'),
            style: const TextStyle(
              color: Color(0xFF78899A),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            key: const Key('estate-units-next-page'),
            onPressed: isLoading ? null : onNext,
            tooltip: 'Next page',
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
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

enum _EstateUnitCardAction { edit, customerList, deleteEstate }
