import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../shared/api/api_exception.dart';
import '../../shared/auth/auth_session_provider.dart';
import 'customer_order_card.dart';
import 'customer_orders_api.dart';
import 'customer_orders_provider.dart';

class OrderListView extends StatefulWidget {
  const OrderListView({super.key});

  @override
  State<OrderListView> createState() => _OrderListViewState();
}

class _OrderListViewState extends State<OrderListView> {
  Future<List<CustomerOrder>>? _orders;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _orders ??= _loadOrders();
  }

  Future<List<CustomerOrder>> _loadOrders() {
    return context.read<CustomerOrdersApi>().getOrders(
      accessToken: context.read<AuthSessionProvider>().accessToken,
    );
  }

  void _retry() {
    setState(() {
      _orders = _loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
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
              Expanded(child: _buildOrderList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderList() {
    final orders = _orders;
    if (orders == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }

    return FutureBuilder<List<CustomerOrder>>(
      future: orders,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is ApiException
              ? error.message
              : error.toString();
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTypography.description,
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    key: const Key('orders-retry'),
                    onPressed: _retry,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }

        final items = snapshot.data ?? const <CustomerOrder>[];
        if (items.isEmpty) {
          return const Center(
            child: Text('No orders yet.', style: AppTypography.description),
          );
        }

        return ListView.separated(
          key: const Key('customer-order-list'),
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (context, index) =>
              CustomerOrderCard(order: items[index]),
        );
      },
    );
  }
}
