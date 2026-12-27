/// Central Razorpay configuration.
///
/// SECURITY: Only store the public Key ID (`rzp_test_...` / `rzp_live_...`)
/// inside the Flutter app. NEVER place your Key Secret in client code.
class PaymentConstants {
  const PaymentConstants._();

  /// Toggle between frontend-only Test/Demo mode and a real backend API.
  ///
  /// - `true`: opens Razorpay Test checkout directly without a backend order API.
  /// - `false`: calls [createOrderEndpoint] and [verifyPaymentEndpoint] on your server.
  static const bool useDemoMode = true;

  /// Public Razorpay Key ID (Test Mode).
  static const String razorpayKeyId = 'rzp_test_UGyhpE0Dbxt0eJ';

  /// Theme color matching TrustCart's primary brand color.
  static const String checkoutThemeHex = '#3B1D8F';

  /// Backend API endpoints used when [useDemoMode] is `false`.
  static const String createOrderEndpoint = '/payments/create-order';
  static const String verifyPaymentEndpoint = '/payments/verify';
}
