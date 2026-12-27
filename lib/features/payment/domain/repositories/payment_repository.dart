import 'package:trustcart/features/cart/domain/entities/cart_item.dart';
import 'package:trustcart/features/payment/domain/entities/payment_result.dart';

/// Contract for backend payment order creation and verification.
abstract class PaymentRepository {
  /// Creates an order before opening Razorpay checkout.
  Future<PaymentOrder> createOrder({
    required double amount,
    required List<CartItem> items,
  });

  /// Verifies the payment signature after checkout succeeds.
  Future<bool> verifyPayment({
    required String paymentId,
    String? orderId,
    String? signature,
  });
}
