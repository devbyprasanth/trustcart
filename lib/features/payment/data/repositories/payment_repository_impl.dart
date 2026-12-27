import 'package:trustcart/core/constants/payment_constants.dart';
import 'package:trustcart/core/network/dio_client.dart';
import 'package:trustcart/features/cart/domain/entities/cart_item.dart';
import 'package:trustcart/features/payment/domain/entities/payment_result.dart';
import 'package:trustcart/features/payment/domain/repositories/payment_repository.dart';

/// Production-safe payment repository with a local Test/Demo mode toggle.
class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl();

  @override
  Future<PaymentOrder> createOrder({
    required double amount,
    required List<CartItem> items,
  }) async {
    final amountInPaise = (amount * 100).round();

    if (PaymentConstants.useDemoMode) {
      // In Demo/Test mode we omit orderId so Razorpay opens directly using
      // only the public rzp_test_ Key ID (no Key Secret in client code).
      return PaymentOrder(
        amountInPaise: amountInPaise,
        currency: 'INR',
        receipt: 'demo_${DateTime.now().millisecondsSinceEpoch}',
      );
    }

    // Production: backend recalculates the total from DB and returns order_id.
    final response = await ApiService.post(
      PaymentConstants.createOrderEndpoint,
      payload: {
        'items': items
            .map(
              (item) => {
                'productId': item.product.id,
                'quantity': item.quantity,
              },
            )
            .toList(),
      },
    );

    final data = (response.data as Map<String, dynamic>?) ?? const {};
    return PaymentOrder(
      orderId: data['orderId'] as String?,
      amountInPaise: (data['amount'] as num?)?.toInt() ?? amountInPaise,
      currency: (data['currency'] as String?) ?? 'INR',
      receipt: data['receipt'] as String?,
    );
  }

  @override
  Future<bool> verifyPayment({
    required String paymentId,
    String? orderId,
    String? signature,
  }) async {
    if (PaymentConstants.useDemoMode) {
      return paymentId.isNotEmpty;
    }

    // Production: backend validates HMAC-SHA256 signature with Key Secret.
    final response = await ApiService.post(
      PaymentConstants.verifyPaymentEndpoint,
      payload: {
        'paymentId': paymentId,
        'orderId': orderId,
        'signature': signature,
      },
    );

    final data = (response.data as Map<String, dynamic>?) ?? const {};
    return (data['verified'] as bool?) ?? false;
  }
}
