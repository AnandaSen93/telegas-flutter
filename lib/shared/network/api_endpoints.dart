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

  // Shared across roles: initial profile and role selection pages.
  static const profile = '$apiPrefix/app/profile';
  static const roles = '$apiPrefix/app/roles';
}
