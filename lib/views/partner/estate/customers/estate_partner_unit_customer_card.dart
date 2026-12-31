import 'package:flutter/material.dart';

class EstatePartnerUnitCustomerCard extends StatelessWidget {
  const EstatePartnerUnitCustomerCard({
    super.key,
    this.customerId,
    required this.customerName,
    this.email,
    this.phone,
    required this.unitNumber,
    required this.status,
    required this.onTap,
  });

  final String? customerId;
  final String customerName;
  final String? email;
  final String? phone;
  final String unitNumber;
  final String status;
  final VoidCallback onTap;

  static const _ink = Color(0xFF1F3448);
  static const _orange = Color(0xFFFF5A12);

  @override
  Widget build(BuildContext context) {
    final unitKey = unitNumber.replaceAll(' ', '-').toLowerCase();
    final cardKey = customerId == null
        ? unitKey
        : '$unitKey-${customerId!.replaceAll(' ', '-').toLowerCase()}';
    final initials = customerName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('estate-unit-customer-card-$cardKey'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFF0DCD0)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFFFE9DF),
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: _orange,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        'Resident · $unitNumber',
                        if (phone?.trim().isNotEmpty ?? false) phone!.trim(),
                        if (email?.trim().isNotEmpty ?? false) email!.trim(),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF78899A),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE9DF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: _orange,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.edit_outlined,
                color: Color(0xFF78899A),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
