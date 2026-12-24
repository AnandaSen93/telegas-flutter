import 'package:flutter/material.dart';

import '../../../shared/theme/app_design.dart';
import '../../../shared/models/job_status.dart';
import 'customer_orders_provider.dart';

class CustomerOrderCard extends StatelessWidget {
  const CustomerOrderCard({super.key, required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('order-card-${order.id}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                color: AppColors.accent,
              ),
              const Spacer(),
              Icon(
                Icons.circle,
                color: order.status == JobStatus.completed
                    ? const Color(0xFF31D58A)
                    : AppColors.accent,
                size: 7,
              ),
              const SizedBox(width: 5),
              Text(order.statusLabel, style: AppTypography.cardDescription),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            order.productName,
            style: const TextStyle(
              fontFamily: AppTypography.headingFontFamily,
              color: AppColors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${order.id} · ${order.subtitle ?? 'Telegas (ID: 953)'}',
            style: AppTypography.cardDescription,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var index = 0; index < 4; index++) ...[
                Expanded(
                  child: _OrderProgress(
                    key: Key('order-progress-$index'),
                    color: index < order.deliveryProgressSteps
                        ? AppColors.accent
                        : AppColors.navy,
                  ),
                ),
                if (index != 3) const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 6),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Requested',
                  textAlign: TextAlign.center,
                  style: AppTypography.cardDescription,
                ),
              ),
              Expanded(
                child: Text(
                  'Accepted',
                  textAlign: TextAlign.center,
                  style: AppTypography.cardDescription,
                ),
              ),
              Expanded(
                child: Text(
                  'On the way',
                  textAlign: TextAlign.center,
                  style: AppTypography.cardDescription,
                ),
              ),
              Expanded(
                child: Text(
                  'Completed',
                  textAlign: TextAlign.center,
                  style: AppTypography.cardDescription,
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.borderMuted, height: 22),
          Row(
            children: [
              Icon(
                Icons.circle,
                color: order.status == JobStatus.completed
                    ? const Color(0xFF31D58A)
                    : AppColors.accent,
                size: 7,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  order.statusMessage,
                  style: AppTypography.cardDescription,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                order.estimatedDelivery,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderProgress extends StatelessWidget {
  const _OrderProgress({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(height: 3, color: color);
  }
}
