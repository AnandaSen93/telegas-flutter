import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../home/distributor_home_api.dart';
import '../home/distributor_home_provider.dart';
import '../../../shared/models/job_status.dart';
import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import 'distributor_orders_api.dart';
import 'distributor_orders_provider.dart';
import '../technicians/distributor_technicians_api.dart';
import '../technicians/distributor_technicians_provider.dart';

Future<void> showDistributorOrderAssignmentSheet(
  BuildContext context, {
  required String orderId,
  int? apiOrderId,
  required String customerName,
  required String orderSummary,
  required JobStatus status,
  DistributorOrder? order,
  String? deliveryDate,
  String? deliveryTimeSlot,
}) {
  final techniciansProvider = context.read<DistributorTechniciansProvider>();
  final ordersProvider = context.read<DistributorOrdersProvider>();
  final homeProvider = context.read<DistributorHomeProvider>();
  return showAppBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: 0.8,
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider.value(value: techniciansProvider),
                ChangeNotifierProvider.value(value: ordersProvider),
                ChangeNotifierProvider.value(value: homeProvider),
              ],
              child: DistributorOrderAssignmentSheet(
                orderId: orderId,
                apiOrderId: apiOrderId,
                customerName: customerName,
                orderSummary: orderSummary,
                status: status,
                order: order,
                deliveryDate: deliveryDate,
                deliveryTimeSlot: deliveryTimeSlot,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class DistributorOrderAssignmentSheet extends StatefulWidget {
  const DistributorOrderAssignmentSheet({
    super.key,
    required this.orderId,
    this.apiOrderId,
    required this.customerName,
    required this.orderSummary,
    required this.status,
    this.order,
    this.deliveryDate,
    this.deliveryTimeSlot,
  });

  final String orderId;
  final int? apiOrderId;
  final String customerName;
  final String orderSummary;
  final JobStatus status;
  final DistributorOrder? order;
  final String? deliveryDate;
  final String? deliveryTimeSlot;

  @override
  State<DistributorOrderAssignmentSheet> createState() =>
      _DistributorOrderAssignmentSheetState();
}

class _DistributorOrderAssignmentSheetState
    extends State<DistributorOrderAssignmentSheet> {
  static const _background = Color(0xFFFFF4EE);
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _orange = AppColors.accent;
  int? _selectedTechnicianId;
  bool _paymentConfirmed = true;
  bool _customerNotified = true;
  bool _techniciansLoadStarted = false;
  bool _isSubmittingAssignment = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_techniciansLoadStarted) return;
    _techniciansLoadStarted = true;
    if (!(widget.order?.canAssign ?? true)) return;
    final provider = context.read<DistributorTechniciansProvider>();
    if (provider.hasLoaded || provider.isLoading) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadTechnicians();
    });
  }

  void _loadTechnicians({bool forceReload = false}) {
    unawaited(
      context.read<DistributorTechniciansProvider>().loadPage(
        context.read<DistributorTechniciansApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
        forceReload: forceReload,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final techniciansProvider = context.watch<DistributorTechniciansProvider>();
    final canAssign = widget.order?.canAssign ?? true;
    final selectedTechnicianId = _effectiveTechnicianId(techniciansProvider);
    final canSubmitAssignment =
        canAssign &&
        (widget.apiOrderId ?? widget.order?.id) != null &&
        selectedTechnicianId != null &&
        techniciansProvider.hasLoaded &&
        techniciansProvider.technicians.isNotEmpty &&
        !techniciansProvider.isLoading &&
        !_isSubmittingAssignment;
    return Material(
      key: const Key('distributor-order-assignment-sheet'),
      color: _background,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 42,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD8E1E8),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            _header(context),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Divider(height: 1, color: Color(0xFFF0D7CA)),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('distributor-order-assignment-scroll'),
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _customerSummary(),
                    if (widget.order != null) ...[
                      const SizedBox(height: 12),
                      _orderDetails(widget.order!),
                    ] else if (widget.deliveryDate != null ||
                        widget.deliveryTimeSlot != null) ...[
                      const SizedBox(height: 12),
                      _deliveryScheduleDetails(),
                    ],
                    if (widget.order?.technician case final technician?) ...[
                      const SizedBox(height: 12),
                      _technicianDetails(technician),
                    ],
                    if (canAssign) ...[
                      const SizedBox(height: 12),
                      _technicianField(techniciansProvider),
                      const SizedBox(height: 12),
                      _dispatchInstructions(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _confirmationOption(
                              keyName: 'distributor-order-payment-confirmed',
                              title: 'Payment confirmed',
                              value: _paymentConfirmed,
                              onChanged: (value) =>
                                  setState(() => _paymentConfirmed = value),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _confirmationOption(
                              keyName: 'distributor-order-customer-notified',
                              title: 'Customer Notified on Save',
                              value: _customerNotified,
                              onChanged: (value) =>
                                  setState(() => _customerNotified = value),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (canAssign)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: OutlinedButton(
                          key: const Key('distributor-order-detail-reject'),
                          onPressed: _isSubmittingAssignment
                              ? null
                              : _submitRejection,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _orange,
                            side: const BorderSide(color: _orange, width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Reject',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: FilledButton.icon(
                          key: const Key(
                            'distributor-order-schedule-and-assign',
                          ),
                          onPressed: canSubmitAssignment
                              ? () => _submitAssignment(selectedTechnicianId)
                              : null,
                          iconAlignment: IconAlignment.end,
                          icon: _isSubmittingAssignment
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.arrow_forward, size: 18),
                          label: const Text(
                            'Schedule and assign',
                            textAlign: TextAlign.center,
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
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              color: _orange,
              size: 25,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DISTRIBUTOR',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.orderId,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('distributor-order-assignment-close'),
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _orange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            icon: const Icon(Icons.close, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _customerSummary() {
    final order = widget.order;
    final initials = widget.customerName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final summary = order == null
        ? widget.orderSummary
        : [
            if (order.paymentStatus.isNotEmpty)
              _displayStatus(order.paymentStatus),
            order.summary,
            if (order.totalAmount > 0) order.formattedTotal,
          ].join('  •  ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFFFF2EC),
            child: Text(
              initials,
              style: const TextStyle(
                color: _ink,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2EC),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.circle, color: _orange, size: 7),
                const SizedBox(width: 5),
                Text(
                  widget.status.label,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderDetails(DistributorOrder order) {
    final details = <Widget>[
      if (order.orderType.isNotEmpty)
        _detailRow('ORDER TYPE', _displayStatus(order.orderType)),
      if (order.formattedAddress.isNotEmpty)
        _detailRow('DELIVERY ADDRESS', order.formattedAddress),
      if (order.landmark != null && order.landmark!.isNotEmpty)
        _detailRow('LANDMARK', order.landmark!),
      if (order.customerPhone != null)
        _detailRow('CUSTOMER PHONE', order.customerPhone!),
      if (order.customerEmail != null)
        _detailRow('CUSTOMER EMAIL', order.customerEmail!),
      if (order.deliveryDate != null || order.deliveryTimeSlot != null)
        _detailRow(
          'DELIVERY / JOB SCHEDULE',
          [
            order.deliveryDate,
            if (order.deliveryTimeSlot != null) order.deliveryTimeSlot,
          ].whereType<String>().where((value) => value.isNotEmpty).join(' · '),
        ),
      if (order.paymentStatus.isNotEmpty)
        _detailRow('PAYMENT STATUS', _displayStatus(order.paymentStatus)),
      if (order.logStatus.isNotEmpty)
        _detailRow('DISTRIBUTOR STATUS', _displayStatus(order.logStatus)),
      if (order.orderStatus.isNotEmpty)
        _detailRow('ORDER STATUS', _displayStatus(order.orderStatus)),
      if (order.deliveryStatus.isNotEmpty)
        _detailRow('DELIVERY STATUS', _displayStatus(order.deliveryStatus)),
      for (final item in order.items)
        _detailRow(
          'ORDER ITEM',
          [
            '${item.itemName} × ${item.quantity}',
            if (item.sku.isNotEmpty) item.sku,
            '${_formatAmount(item.unitPrice, order.currency)} each',
            _formatAmount(item.totalPrice, order.currency),
          ].join(' · '),
        ),
      if (order.subtotal != null)
        _detailRow('SUBTOTAL', _formatAmount(order.subtotal!, order.currency)),
      if (order.discountAmount != null)
        _detailRow(
          'DISCOUNT',
          _formatAmount(order.discountAmount!, order.currency),
        ),
      if (order.taxAmount != null)
        _detailRow('TAX', _formatAmount(order.taxAmount!, order.currency)),
      if (order.deliveryFee != null)
        _detailRow(
          'DELIVERY FEE',
          _formatAmount(order.deliveryFee!, order.currency),
        ),
      if (order.deliveryNote != null && order.deliveryNote!.isNotEmpty)
        _detailRow('DELIVERY NOTE', order.deliveryNote!),
      if (order.customerNotes != null && order.customerNotes!.isNotEmpty)
        _detailRow('CUSTOMER NOTES', order.customerNotes!),
    ];
    return Container(
      key: const Key('distributor-order-details'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: details,
      ),
    );
  }

  Widget _deliveryScheduleDetails() {
    final schedule = [
      widget.deliveryDate,
      widget.deliveryTimeSlot,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
    return Container(
      key: const Key('distributor-order-schedule-details'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: _detailRow('DELIVERY / JOB SCHEDULE', schedule),
    );
  }

  Widget _technicianDetails(DistributorOrderTechnician technician) {
    final details = [
      if (technician.email.isNotEmpty) technician.email,
      if (technician.phone.isNotEmpty) technician.phone,
      if (technician.employeeCode.isNotEmpty) technician.employeeCode,
      if (technician.vehicleType.isNotEmpty)
        _displayStatus(technician.vehicleType),
      if (technician.availabilityStatus.isNotEmpty)
        _displayStatus(technician.availabilityStatus),
    ].join(' · ');
    return Container(
      key: const Key('distributor-order-assigned-technician'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ASSIGNED TECHNICIAN',
            style: TextStyle(
              color: Color(0xFF9AA5B1),
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            technician.name,
            style: const TextStyle(
              color: _ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(details, style: const TextStyle(color: _muted, fontSize: 11)),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF9AA5B1),
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }

  String _displayStatus(String value) {
    return value
        .toLowerCase()
        .split('_')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  String _formatAmount(num amount, String currency) {
    final formatted = amount % 1 == 0
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return '${currency == 'GHS' ? 'GH¢' : currency} $formatted'.trim();
  }

  Widget _technicianField(DistributorTechniciansProvider provider) {
    final technicians = provider.technicians;
    final selectedTechnicianId = _effectiveTechnicianId(provider);
    return Container(
      key: const Key('distributor-technician-assignment-field'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline, color: _muted, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TECHNICIAN ASSIGNMENT',
                  style: TextStyle(
                    color: Color(0xFF9AA5B1),
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (provider.isLoading && !provider.hasLoaded)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 9),
                        Text(
                          'Loading technicians...',
                          style: TextStyle(color: _muted, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                else if (!provider.hasLoaded && provider.error != null)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          provider.error!,
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _loadTechnicians(forceReload: true),
                        child: const Text('Retry'),
                      ),
                    ],
                  )
                else if (technicians.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      provider.isLoading
                          ? 'Loading technicians...'
                          : 'No technicians are available.',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  )
                else
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      key: const Key('distributor-order-technician'),
                      value: selectedTechnicianId,
                      isExpanded: true,
                      isDense: true,
                      style: const TextStyle(color: _muted, fontSize: 12),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: _muted,
                        size: 20,
                      ),
                      items: [
                        for (final technician in technicians)
                          DropdownMenuItem(
                            key: Key(
                              'distributor-technician-option-${technician.id}',
                            ),
                            value: technician.id,
                            child: Text(
                              _technicianOptionLabel(technician),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: provider.isLoading
                          ? null
                          : (nextId) {
                              if (nextId != null) {
                                setState(() {
                                  _selectedTechnicianId = nextId;
                                });
                              }
                            },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int? _effectiveTechnicianId(DistributorTechniciansProvider provider) {
    final technicians = provider.technicians;
    if (technicians.any(
      (technician) => technician.id == _selectedTechnicianId,
    )) {
      return _selectedTechnicianId;
    }
    return technicians.isEmpty ? null : technicians.first.id;
  }

  Future<void> _submitAssignment(int? technicianId) async {
    final orderId = widget.apiOrderId ?? widget.order?.id;
    if (_isSubmittingAssignment || orderId == null || technicianId == null) {
      return;
    }
    final accessToken = context.read<AuthSessionProvider>().accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your login session has expired. Please sign in again.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmittingAssignment = true);
    try {
      final ordersApi = context.read<DistributorOrdersApi>();
      await ordersApi.acceptOrder(
        accessToken: accessToken,
        orderId: orderId,
        technicianId: technicianId,
      );
      if (!mounted) return;

      _closeAndRefresh(accessToken, ordersApi);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSubmittingAssignment = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _submitRejection() async {
    final orderId = widget.apiOrderId ?? widget.order?.id;
    if (_isSubmittingAssignment || orderId == null) return;
    final accessToken = context.read<AuthSessionProvider>().accessToken;
    if (accessToken == null || accessToken.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your login session has expired. Please sign in again.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmittingAssignment = true);
    try {
      final ordersApi = context.read<DistributorOrdersApi>();
      await ordersApi.rejectOrder(accessToken: accessToken, orderId: orderId);
      if (!mounted) return;
      _closeAndRefresh(accessToken, ordersApi);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _isSubmittingAssignment = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _closeAndRefresh(String accessToken, DistributorOrdersApi ordersApi) {
    final ordersProvider = context.read<DistributorOrdersProvider>();
    final homeApi = context.read<DistributorHomeApi>();
    final homeProvider = context.read<DistributorHomeProvider>();
    Navigator.of(context).pop();
    unawaited(
      ordersProvider.loadPage(
        ordersApi,
        accessToken: accessToken,
        page: ordersProvider.page,
        forceReload: true,
      ),
    );
    unawaited(
      homeProvider.loadHomepage(
        homeApi,
        accessToken: accessToken,
        forceReload: true,
      ),
    );
  }

  String _technicianOptionLabel(DistributorTechnician technician) {
    final availability = technician.availabilityStatus;
    final status = availability == null || availability.isEmpty
        ? technician.status
        : availability;
    return status == null || status.isEmpty
        ? technician.name
        : '${technician.name} · ${_displayStatus(status)}';
  }

  Widget _dispatchInstructions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.schedule_outlined, color: _muted, size: 20),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DISPATCH INSTRUCTIONS',
                  style: TextStyle(
                    color: Color(0xFF9AA5B1),
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                const TextField(
                  key: Key('distributor-order-dispatch-instructions'),
                  minLines: 2,
                  maxLines: 3,
                  style: TextStyle(color: _muted, fontSize: 12),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText:
                        'Please notify us at least 15 minutes before your arrival.',
                    hintStyle: TextStyle(color: _muted, fontSize: 12),
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _confirmationOption({
    required String keyName,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: Key(keyName),
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              Checkbox(
                value: value,
                onChanged: (checked) {
                  if (checked != null) {
                    onChanged(checked);
                  }
                },
                activeColor: _orange,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _orange,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
