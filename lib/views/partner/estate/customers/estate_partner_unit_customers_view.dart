import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import '../../../shared/auth/auth_session_provider.dart';
import '../units/estate_partner_units_provider.dart';
import 'estate_partner_add_customer_view.dart';
import 'estate_partner_customers_api.dart';
import 'estate_partner_unit_customer_card.dart';

class EstatePartnerUnitCustomersView extends StatefulWidget {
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

  @override
  State<EstatePartnerUnitCustomersView> createState() =>
      _EstatePartnerUnitCustomersViewState();
}

class _EstatePartnerUnitCustomersViewState
    extends State<EstatePartnerUnitCustomersView> {
  static const _background = Color(0xFFFFF4EE);
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _orange = Color(0xFFFF5A12);

  EstatePartnerCustomersPage? _customersPage;
  String? _error;
  var _isLoading = true;
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadPage(1);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                          '${widget.unit.unitNumber} · ${widget.unit.statusLabel}',
                          style: const TextStyle(color: _muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildCustomerList()),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerList() {
    final page = _customersPage;
    if (page == null && _isLoading) {
      return const Center(
        child: CircularProgressIndicator(key: Key('estate-customers-loading')),
      );
    }
    if (page == null && _error != null) {
      return _message(
        _error!,
        actionLabel: 'Try again',
        onRetry: () => _loadPage(1),
      );
    }
    if (page != null && page.items.isEmpty && _error != null) {
      return _message(
        _error!,
        actionLabel: 'Retry',
        onRetry: () => _loadPage(page.page),
      );
    }
    if (page == null || page.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline, color: _orange, size: 44),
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
                'No customer is currently assigned to ${widget.unit.unitNumber}.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: _isLoading ? null : () => _loadPage(page.page),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView(
            key: const Key('estate-unit-customers-list'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            children: [
              for (var index = 0; index < page.items.length; index++) ...[
                EstatePartnerUnitCustomerCard(
                  customerId: page.items[index].id?.toString(),
                  customerName: page.items[index].name,
                  email: page.items[index].email,
                  phone: page.items[index].phone,
                  unitNumber: widget.unit.unitNumber,
                  status: page.items[index].status ?? widget.unit.statusLabel,
                  onTap: () => _editCustomer(page.items[index]),
                ),
                if (index != page.items.length - 1) const SizedBox(height: 10),
              ],
              if (page.totalPages > 1) ...[
                const SizedBox(height: 8),
                _PaginationControls(
                  page: page.page,
                  totalPages: page.totalPages,
                  isLoading: _isLoading,
                  onPrevious: page.page > 1
                      ? () => _loadPage(page.page - 1)
                      : null,
                  onNext: page.page < page.totalPages
                      ? () => _loadPage(page.page + 1)
                      : null,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _message(
    String message, {
    required String actionLabel,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _isLoading ? null : onRetry,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadPage(int page) async {
    final estateId = widget.unit.id;
    if (estateId == null) {
      setState(() {
        _error = 'Unable to load customers: estate ID is missing.';
        _isLoading = false;
      });
      return;
    }
    final accessToken = context.read<AuthSessionProvider>().accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      setState(() {
        _error = 'Your login session has expired. Please sign in again.';
        _isLoading = false;
      });
      return;
    }
    final api = context.read<EstatePartnerCustomersApi>();
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await api.getCustomers(
        accessToken: accessToken,
        estateId: estateId,
        page: page,
      );
      if (!mounted) return;
      setState(() {
        _customersPage = result;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _editCustomer(EstatePartnerCustomer customer) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EstatePartnerAddCustomerView(
          estateName: widget.estateName,
          estateCode: widget.estateCode,
          estateRegion: widget.estateRegion,
          estateId: widget.unit.id,
          customer: customer,
          assignedUnit: widget.unit.unitNumber,
        ),
      ),
    );
    if (!mounted || updated != true) return;
    await _loadPage(_customersPage?.page ?? 1);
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          key: const Key('estate-customers-previous-page'),
          onPressed: isLoading ? null : onPrevious,
          tooltip: 'Previous page',
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          'Page $page of $totalPages',
          style: const TextStyle(color: Color(0xFF78899A), fontSize: 12),
        ),
        IconButton(
          key: const Key('estate-customers-next-page'),
          onPressed: isLoading ? null : onNext,
          tooltip: 'Next page',
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
