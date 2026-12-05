import 'package:flutter/material.dart';

import '../../../shared/models/job_status.dart';
import '../../../shared/theme/app_design.dart';

Future<void> showDistributorOrderAssignmentSheet(
  BuildContext context, {
  required String orderId,
  required String customerName,
  required String orderSummary,
  required JobStatus status,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.8,
      child: DistributorOrderAssignmentSheet(
        orderId: orderId,
        customerName: customerName,
        orderSummary: orderSummary,
        status: status,
      ),
    ),
  );
}

class DistributorOrderAssignmentSheet extends StatefulWidget {
  const DistributorOrderAssignmentSheet({
    super.key,
    required this.orderId,
    required this.customerName,
    required this.orderSummary,
    required this.status,
  });

  final String orderId;
  final String customerName;
  final String orderSummary;
  final JobStatus status;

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
  static const _schedules = [
    'Tomorrow, 11am – 3pm',
    'Today, 3pm – 7pm',
    'Tomorrow, 3pm – 7pm',
  ];
  static const _technicians = [
    'Daniel K. Addo · Available',
    'Grace Owusu · Available',
    'Noah Mensah · Available',
  ];

  String _schedule = _schedules.first;
  String _technician = _technicians.first;
  bool _paymentConfirmed = true;
  bool _customerNotified = true;

  @override
  Widget build(BuildContext context) {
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
                    const SizedBox(height: 12),
                    _selectField(
                      keyName: 'distributor-order-schedule',
                      label: 'DELIVERY / JOB SCHEDULE',
                      icon: Icons.schedule_outlined,
                      value: _schedule,
                      values: _schedules,
                      onChanged: (value) => setState(() => _schedule = value),
                    ),
                    const SizedBox(height: 12),
                    _selectField(
                      keyName: 'distributor-order-technician',
                      label: 'TECHNICIAN ASSIGNMENT',
                      icon: Icons.person_outline,
                      value: _technician,
                      values: _technicians,
                      onChanged: (value) => setState(() => _technician = value),
                    ),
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
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  key: const Key('distributor-order-schedule-and-assign'),
                  onPressed: () {
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.of(context).pop();
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Order assignment is not connected yet.',
                          ),
                        ),
                      );
                  },
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text(
                    'Schedule and assign',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
    final initials = widget.customerName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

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
                  'Paid  •  ${widget.orderSummary}  •  4.2 km',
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

  Widget _selectField({
    required String keyName,
    required String label,
    required IconData icon,
    required String value,
    required List<String> values,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: _muted, size: 20),
          const SizedBox(width: 9),
          Expanded(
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
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: Key(keyName),
                    value: value,
                    isExpanded: true,
                    isDense: true,
                    style: const TextStyle(color: _muted, fontSize: 12),
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: _muted,
                      size: 20,
                    ),
                    items: [
                      for (final item in values)
                        DropdownMenuItem(value: item, child: Text(item)),
                    ],
                    onChanged: (nextValue) {
                      if (nextValue != null) {
                        onChanged(nextValue);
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
