import '../../../shared/models/job_status.dart';

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.productName,
    required this.status,
    required this.statusMessage,
    required this.estimatedDelivery,
    this.deliveryStatus,
    this.subtitle,
  });

  final String id;
  final String productName;
  final JobStatus status;
  final String statusMessage;
  final String estimatedDelivery;
  final JobStatus? deliveryStatus;
  final String? subtitle;

  factory CustomerOrder.fromOrderData({
    required int orderId,
    required String orderNumber,
    required String itemName,
    required String orderStatus,
    required String deliveryStatus,
  }) {
    final status = _jobStatus('$orderStatus $deliveryStatus');

    return CustomerOrder(
      id: orderNumber,
      productName: itemName,
      status: status,
      deliveryStatus: _jobStatus(deliveryStatus),
      statusMessage: switch (status) {
        JobStatus.requested => 'Your request has been received',
        JobStatus.accepted => 'Your order is being prepared',
        JobStatus.onTheWay => 'Driver is on the way',
        JobStatus.completed => 'Order delivered successfully',
      },
      estimatedDelivery: status == JobStatus.completed
          ? 'Delivered'
          : 'ETA unavailable',
      subtitle: 'Telegas (ID: $orderId)',
    );
  }

  String get statusLabel => status.label;

  int get completedProgressSteps => switch (status) {
    JobStatus.requested => 1,
    JobStatus.accepted => 2,
    JobStatus.onTheWay => 3,
    JobStatus.completed => 4,
  };

  int get deliveryProgressSteps => switch (deliveryStatus ?? status) {
    JobStatus.requested => 1,
    JobStatus.accepted => 2,
    JobStatus.onTheWay => 3,
    JobStatus.completed => 4,
  };
}

JobStatus _jobStatus(String value) {
  final normalizedStatus = value.toUpperCase().replaceAll(
    RegExp(r'[^A-Z]+'),
    '_',
  );
  if (normalizedStatus.contains('COMPLETED') ||
      normalizedStatus.contains('DELIVERED')) {
    return JobStatus.completed;
  }
  if (normalizedStatus.contains('ON_THE_WAY') ||
      normalizedStatus.contains('IN_TRANSIT') ||
      normalizedStatus.contains('OUT_FOR_DELIVERY')) {
    return JobStatus.onTheWay;
  }
  if (normalizedStatus.contains('ACCEPTED') ||
      normalizedStatus.contains('PROCESSING') ||
      normalizedStatus.contains('CONFIRMED')) {
    return JobStatus.accepted;
  }
  return JobStatus.requested;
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
