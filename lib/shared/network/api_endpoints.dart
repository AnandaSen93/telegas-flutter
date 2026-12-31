class ApiEndpoints {
  // test changes
  ApiEndpoints._();

  static const apiPrefix = '/api/v1';

  // Initial pages: login, registration, verification, and password recovery.
  static const sendPreRegistrationEmailVerification =
      '$apiPrefix/app/auth/email/send-verification';
  static const resendPreRegistrationEmailVerification =
      '$apiPrefix/app/auth/email/resend-verification';
  static const verifyPreRegistrationEmail = '$apiPrefix/app/auth/email/verify';
  static const register = '$apiPrefix/app/auth/register';
  static const login = '$apiPrefix/app/auth/login';
  static const sendOtp = '$apiPrefix/app/auth/send-otp';
  static const verifyOtp = '$apiPrefix/app/auth/verify-otp';
  static const forgotPassword = '$apiPrefix/app/auth/forgot-password';
  static const changePassword = '$apiPrefix/app/auth/change-password';

  // Affiliate role: registration page and affiliate profile page.
  static const affiliatePartnerTypes =
      '$apiPrefix/app/auth/affiliate/partner-types';
  static const affiliateProfile = '$apiPrefix/app/affiliate/profile';
  static const affiliateHomepage = '$apiPrefix/app/affiliate/homepage';
  static const affiliateCustomers = '$apiPrefix/app/affiliate/customers';
  static const affiliateEarningAndSettlementLogs =
      '$apiPrefix/app/affiliate/earning-and-settlement-logs';

  // Customer role: customer list and customer details pages.
  static const customers = '$apiPrefix/app/customers';
  static String customerById(int customerId) => '$customers/$customerId';
  static const customerAddress = '$apiPrefix/app/customer/address';
  static const customerHomepage = '$apiPrefix/app/customer/homepage';
  static const customerRefill = '$apiPrefix/app/refill';
  static const customerRefillOrder = '$apiPrefix/app/refill/order';
  static const customerDeliveryTimeslots = '$apiPrefix/app/delivery-timeslots';
  static const customerOrders = '$apiPrefix/app/orders';
  static const customerSubscriptionPurchase =
      '$apiPrefix/app/subscriptions/purchase';
  static const customerIotDeviceAssign = '$apiPrefix/app/iot/devices/assign';

  // Distributor role: distributor list, nearby, and details pages.
  static const distributors = '$apiPrefix/app/distributors';
  static const nearbyDistributors = '$apiPrefix/app/distributors/nearby';
  static const distributorHomepage = '$apiPrefix/app/distributor/homepage';
  static const distributorOrders = '$apiPrefix/app/distributor/orders';
  static String distributorOrderAccept(int orderId) =>
      '$distributorOrders/$orderId/accept';
  static String distributorOrderReject(int orderId) =>
      '$distributorOrders/$orderId/reject';
  static const distributorTechnicians =
      '$apiPrefix/app/distributor/technicians';
  static String distributorById(int distributorId) =>
      '$distributors/$distributorId';

  // Estate manager role: dashboard.
  static const estateManagerHomepage = '$apiPrefix/app/estate-manager/homepage';
  static const estateManagerEstates = '$apiPrefix/app/estate-manager/estates';
  static String estateManagerEstateById(int estateId) =>
      '$estateManagerEstates/$estateId';
  static const estateManagerCustomers =
      '$apiPrefix/app/estate-manager/customers';
  static String estateManagerCustomerById(int customerId) =>
      '$estateManagerCustomers/$customerId';
  static const estateManagerEarningAndSettlementLogs =
      '$apiPrefix/app/estate-manager/earning-and-settlement-logs';

  // Technician role: technician dashboard.
  static const technicianHomepage = '$apiPrefix/app/technician/homepage';
  static const technicianOrders = '$apiPrefix/app/technician/orders';
  static String technicianOrderDeliveryStatus(int orderId) =>
      '$technicianOrders/$orderId/delivery-status';
  static const technicianHistory = '$apiPrefix/app/technician/history';

  // Shared across roles: initial profile and role selection pages.
  static const profile = '$apiPrefix/app/profile';
  static const roles = '$apiPrefix/app/roles';
}
