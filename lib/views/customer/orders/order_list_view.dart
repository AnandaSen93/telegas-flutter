import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../../shared/widgets/app_back_button.dart';
import 'customer_order_card.dart';
import 'customer_orders_provider.dart';

class OrderListView extends StatelessWidget {
  const OrderListView({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<CustomerOrdersProvider>().orders;

    return Scaffold(
      backgroundColor: AppColors.blue,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.mediumBlue, AppColors.blue],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 18, 12),
                child: Row(
                  children: [
                    AppBackButton(
                      key: const Key('orders-back'),
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        '  Order List',
                        style: TextStyle(
                          fontFamily: AppTypography.headingFontFamily,
                          color: AppColors.white,
                          fontFamily: AppTypography.headingFontFamily,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Text(
                  'Track the status of your recent orders.',
                  style: AppTypography.description,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  key: const Key('customer-order-list'),
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) =>
                      CustomerOrderCard(order: orders[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
