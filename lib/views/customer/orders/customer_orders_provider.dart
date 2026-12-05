import '../../../shared/models/job_status.dart';

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.productName,
    required this.status,
    required this.statusMessage,
    required this.estimatedDelivery,
  });

  final String id;
  final String productName;
  final JobStatus status;
  final String statusMessage;
  final String estimatedDelivery;

  String get statusLabel => status.label;

  int get completedProgressSteps => switch (status) {
    JobStatus.requested => 1,
    JobStatus.accepted => 2,
    JobStatus.onTheWay => 3,
    JobStatus.completed => 4,
  };
}

class CustomerOrdersProvider {
  const CustomerOrdersProvider();

  static const _orders = [
    CustomerOrder(
      id: 'TG-ORD-1001',
      productName: '250 Gal',
      status: JobStatus.onTheWay,
      statusMessage: 'Driver is on the way',
      estimatedDelivery: '18–25 min',
    ),
    CustomerOrder(
      id: 'TG-ORD-1002',
      productName: 'Water Supply',
      status: JobStatus.accepted,
      statusMessage: 'Your order is being prepared',
      estimatedDelivery: 'Today',
    ),
    CustomerOrder(
      id: 'TG-ORD-1003',
      productName: 'Water Supply',
      status: JobStatus.requested,
      statusMessage: 'Your request has been received',
      estimatedDelivery: 'Pending',
    ),
    CustomerOrder(
      id: 'TG-ORD-0996',
      productName: '250 Gal',
      status: JobStatus.completed,
      statusMessage: 'Order delivered successfully',
      estimatedDelivery: 'Delivered',
    ),
  ];

  List<CustomerOrder> get orders => _orders;
}
