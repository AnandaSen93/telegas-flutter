import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../../shared/auth/auth_session_provider.dart';
import 'distributor_order_assignment_sheet.dart';
import 'distributor_orders_api.dart';
import 'distributor_orders_provider.dart';

class DistributorOrdersView extends StatefulWidget {
  const DistributorOrdersView({super.key});

  @override
  State<DistributorOrdersView> createState() => _DistributorOrdersViewState();
}

class _DistributorOrdersViewState extends State<DistributorOrdersView> {
  static const _ink = Color(0xFF1F3448);
  static const _muted = Color(0xFF78899A);
  var _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadPage(context, 1, forceReload: true);
    });
  }

  void _loadPage(BuildContext context, int page, {bool forceReload = false}) {
    unawaited(
      context.read<DistributorOrdersProvider>().loadPage(
        context.read<DistributorOrdersApi>(),
        accessToken: context.read<AuthSessionProvider>().accessToken,
        page: page,
        forceReload: forceReload,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DistributorOrdersProvider>();
    final orders = provider.orders;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Orders',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFontFamily,
                    color: _ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Your distributor orders.',
                  style: TextStyle(color: _muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: SizedBox(
              height: 52,
              child: TextField(
                key: const Key('distributor-orders-search'),
                onChanged: context
                    .read<DistributorOrdersProvider>()
                    .setSearchQuery,
                style: const TextStyle(color: _ink, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search orders...',
                  hintStyle: const TextStyle(color: _muted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: _muted, size: 23),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          if (provider.isLoading && provider.hasLoaded)
            const LinearProgressIndicator(
              key: Key('distributor-orders-loading-more'),
              minHeight: 2,
            ),
          Expanded(
            child: !provider.hasLoaded && provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      key: Key('distributor-orders-loading'),
                    ),
                  )
                : !provider.hasLoaded && provider.error != null
                ? _OrdersMessage(
                    message: provider.error!,
                    actionLabel: 'Try again',
                    onAction: () =>
                        _loadPage(context, provider.page, forceReload: true),
                  )
                : provider.error != null
                ? Column(
                    children: [
                      _OrdersMessage(
                        message: provider.error!,
                        actionLabel: 'Retry',
                        onAction: () => _loadPage(
                          context,
                          provider.page,
                          forceReload: true,
                        ),
                      ),
                      Expanded(child: _ordersList(context, provider, orders)),
                    ],
                  )
                : _ordersList(context, provider, orders),
          ),
        ],
      ),
    );
  }

  Widget _ordersList(
    BuildContext context,
    DistributorOrdersProvider provider,
    List<DistributorOrder> orders,
  ) {
    return ListView.separated(
      key: const Key('distributor-orders-list'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      itemCount: (orders.isEmpty ? 1 : orders.length) + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (orders.isEmpty && index == 0) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              provider.searchQuery.trim().isNotEmpty
                  ? 'No orders match your search.'
                  : 'No active orders on this page.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 13),
            ),
          );
        }
        if (index == (orders.isEmpty ? 1 : orders.length)) {
          return _PaginationControls(
            page: provider.page,
            totalPages: provider.totalPages,
            total: provider.total,
            onPrevious: provider.canGoToPreviousPage
                ? () => _loadPage(context, provider.page - 1)
                : null,
            onNext: provider.canGoToNextPage
                ? () => _loadPage(context, provider.page + 1)
                : null,
          );
        }
        return _OrderCard(
          key: ValueKey(orders[index].logId),
          order: orders[index],
        );
      },
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.page,
    required this.totalPages,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int totalPages;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            key: const Key('distributor-orders-previous-page'),
            tooltip: 'Previous page',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            'Page $page of $totalPages · $total orders',
            style: const TextStyle(color: Color(0xFF78899A), fontSize: 12),
          ),
          IconButton(
            key: const Key('distributor-orders-next-page'),
            tooltip: 'Next page',
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _OrdersMessage extends StatelessWidget {
  const _OrdersMessage({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF78899A), fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({super.key, required this.order});

  final DistributorOrder order;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: Key('distributor-order-${order.orderNumber.toLowerCase()}'),
        onTap: () => showDistributorOrderAssignmentSheet(
          context,
          orderId: order.orderNumber,
          customerName: order.customerName,
          orderSummary: order.summary,
          status: order.status,
          order: order,
        ),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF2EC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: AppColors.accent,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.orderNumber,
                      style: const TextStyle(
                        color: Color(0xFF1F3448),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: order.customerName),
                          const TextSpan(
                            text: '  •  ',
                            style: TextStyle(color: AppColors.accent),
                          ),
                          TextSpan(text: order.summary),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF78899A),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: order.statusBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: order.statusForeground, size: 7),
                    const SizedBox(width: 5),
                    Text(
                      order.statusLabel,
                      style: TextStyle(
                        color: order.statusForeground,
                        fontSize: 10,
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
