import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/theme/app_design.dart';
import 'referral_affiliate_add_customer_sheet.dart';
import 'referral_affiliate_customers_provider.dart';

import '../../../../shared/theme/app_design.dart';

class ReferralAffiliateCustomersView extends StatelessWidget {
  const ReferralAffiliateCustomersView({super.key});

  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  static const _blue = Color(0xFF0690D1);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReferralAffiliateCustomersProvider>();
    final customers = provider.customers;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Customers',
              style: TextStyle(
                fontFamily: AppTypography.headingFontFamily,
                color: _ink,
                fontFamily: AppTypography.headingFontFamily,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Manage your customers from anywhere.',
              style: TextStyle(color: Color(0xFF5F6872), fontSize: 14),
            ),
            const SizedBox(height: 18),
            Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: TextFormField(
                key: const Key('affiliate-customer-search'),
                initialValue: provider.searchQuery,
                onChanged: provider.setSearchQuery,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search customers...',
                  hintStyle: TextStyle(color: _muted, fontSize: 14),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Color(0xFF78899A),
                    size: 30,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 17),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (customers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Text(
                  'No customers match your search.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 14),
                ),
              )
            else
              for (var index = 0; index < customers.length; index++) ...[
                _CustomerCard(
                  customer: customers[index],
                  onTap: () => _openCustomerSheet(
                    context,
                    provider,
                    customer: customers[index],
                  ),
                ),
                if (index != customers.length - 1) const SizedBox(height: 10),
              ],
            const SizedBox(height: 20),
            SizedBox(
              height: 54,
              child: FilledButton.icon(
                key: const Key('affiliate-add-customer'),
                onPressed: () => _openCustomerSheet(context, provider),
                style: FilledButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.add, size: 23),
                label: const Text(
                  'Add Customer',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<void> _openCustomerSheet(
    BuildContext context,
    ReferralAffiliateCustomersProvider provider, {
    ReferralAffiliateCustomer? customer,
  }) async {
    final submittedCustomer =
        await showModalBottomSheet<ReferralAffiliateCustomer>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          builder: (_) => ReferralAffiliateAddCustomerSheet(customer: customer),
        );
    if (!context.mounted || submittedCustomer == null) {
      return;
    }

    if (customer == null) {
      provider.addCustomer(submittedCustomer);
      _showMessage(context, 'Customer added for verification.');
    } else {
      provider.updateCustomer(submittedCustomer);
      _showMessage(context, 'Customer details updated.');
    }
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.customer, required this.onTap});

  final ReferralAffiliateCustomer customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPending = customer.status == AffiliateCustomerStatus.pending;
    final statusColor = isPending
        ? const Color(0xFFFF5C18)
        : const Color(0xFF23944C);
    final statusBackground = isPending
        ? const Color(0xFFFFE9DF)
        : const Color(0xFFD0FFDE);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        key: Key('affiliate-customer-${customer.reference.toLowerCase()}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          constraints: const BoxConstraints(minHeight: 91),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFEDF6FC),
                child: Text(
                  customer.initials,
                  style: const TextStyle(
                    color: Color(0xFF7F9AAF),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ReferralAffiliateCustomersView._ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 7,
                      children: [
                        Text(
                          customer.reference,
                          style: const TextStyle(
                            color: ReferralAffiliateCustomersView._muted,
                            fontSize: 12,
                          ),
                        ),
                        if (customer.note case final note?) ...[
                          const Icon(
                            Icons.circle,
                            color: Color(0xFF0690D1),
                            size: 5,
                          ),
                          Text(
                            note,
                            style: const TextStyle(
                              color: ReferralAffiliateCustomersView._muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: statusColor, size: 7),
                    const SizedBox(width: 5),
                    Text(
                      isPending ? 'Pending' : 'Active',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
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
