abstract final class RoutePaths {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const otp = '/otp';

  static const home = '/home';
  static const newOrder = '/orders/new';
  static const orderDetail = '/orders/:orderId';
  static const history = '/history';
  static const invoice = '/orders/:orderId/invoice';

  static const notifications = '/notifications';

  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const addresses = '/profile/addresses';
  static const paymentMethods = '/profile/payment-methods';
  static const settings = '/profile/settings';

  static String orderDetailOf(String orderId) => '/orders/$orderId';
  static String invoiceOf(String orderId) => '/orders/$orderId/invoice';
}
