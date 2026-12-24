import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/shared/theme/app_design.dart';
import 'package:telegas/views/customer/orders/customer_order_card.dart';
import 'package:telegas/views/customer/orders/customer_orders_provider.dart';

void main() {
  testWidgets('progress lines follow delivery status', (tester) async {
    final order = CustomerOrder.fromOrderData(
      orderId: 95,
      orderNumber: 'TG-ORD-00095',
      itemName: 'Water',
      orderStatus: 'COMPLETED',
      deliveryStatus: 'ON_THE_WAY',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CustomerOrderCard(order: order)),
      ),
    );

    for (var index = 0; index < 4; index++) {
      final progressBar = find.descendant(
        of: find.byKey(Key('order-progress-$index')),
        matching: find.byType(Container),
      );
      expect(
        tester.widget<Container>(progressBar).color,
        index < 3 ? AppColors.accent : AppColors.navy,
      );
    }
  });
}
