/// Represents a payment order created before launching checkout.
class PaymentOrder {
  const PaymentOrder({
    required this.amountInPaise,
    this.currency = 'INR',
    this.orderId,
    this.receipt,
  });

  final int amountInPaise;
  final String currency;

  /// Server-generated Razorpay order ID (required in production mode).
  final String? orderId;
  final String? receipt;
}

enum PaymentStatus { success, failed, cancelled }

/// Normalized outcome returned by the payment gateway.
class PaymentResult {
  const PaymentResult({
    required this.status,
    this.paymentId,
    this.orderId,
    this.signature,
    this.errorMessage,
    this.externalWallet,
  });

  final PaymentStatus status;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final String? errorMessage;
  final String? externalWallet;

  bool get isSuccess => status == PaymentStatus.success;
  bool get isCancelled => status == PaymentStatus.cancelled;
}
