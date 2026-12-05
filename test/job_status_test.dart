import 'package:flutter_test/flutter_test.dart';
import 'package:telegas/shared/models/job_status.dart';
import 'package:telegas/views/customer/orders/customer_orders_provider.dart';

void main() {
  test('job status labels are shared across the project', () {
    expect(JobStatus.values.map((status) => status.label).toList(), [
      'Requested',
      'Accepted',
      'On the way',
      'Completed',
    ]);

    final customerOrderLabels = CustomerOrdersProvider().orders
        .map((order) => order.statusLabel)
        .toSet();
    expect(customerOrderLabels, {
      'Requested',
      'Accepted',
      'On the way',
      'Completed',
    });
  });
}
