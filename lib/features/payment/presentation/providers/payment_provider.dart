import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/features/auth/presentation/providers/auth_provider.dart';
import 'package:trustcart/features/cart/domain/entities/cart_item.dart';
import 'package:trustcart/features/payment/data/repositories/payment_repository_impl.dart';
import 'package:trustcart/features/payment/domain/entities/payment_result.dart';
import 'package:trustcart/features/payment/domain/repositories/payment_repository.dart';
import 'package:trustcart/features/payment/presentation/services/razorpay_service.dart';

class PaymentState {
  const PaymentState({
    this.isProcessing = false,
    this.lastResult,
  });

  final bool isProcessing;
  final PaymentResult? lastResult;

  PaymentState copyWith({
    bool? isProcessing,
    PaymentResult? lastResult,
  }) {
    return PaymentState(
      isProcessing: isProcessing ?? this.isProcessing,
      lastResult: lastResult ?? this.lastResult,
    );
  }
}

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => const PaymentRepositoryImpl(),
);

final razorpayServiceProvider = Provider<RazorpayService>((ref) {
  final service = RazorpayService();
  ref.onDispose(service.dispose);
  return service;
});

/// Orchestrates order creation, Razorpay checkout, and payment verification.
class PaymentNotifier extends Notifier<PaymentState> {
  @override
  PaymentState build() => const PaymentState();

  Future<PaymentResult> payWithRazorpay({
    required double amount,
    required List<CartItem> items,
  }) async {
    if (state.isProcessing) {
      return const PaymentResult(status: PaymentStatus.cancelled);
    }

    state = state.copyWith(isProcessing: true);

    try {
      final repository = ref.read(paymentRepositoryProvider);
      final razorpayService = ref.read(razorpayServiceProvider);
      final authState = ref.read(authProvider);

      final order = await repository.createOrder(
        amount: amount,
        items: items,
      );

      final itemCount = items.fold(0, (sum, item) => sum + item.quantity);
      final result = await razorpayService.openCheckout(
        order: order,
        description:
            '$itemCount ${itemCount == 1 ? 'item' : 'items'} from TrustCart',
        customerName:
            authState.profile?.displayName ?? authState.user?.displayName,
        customerPhone:
            authState.user?.phoneNumber ?? authState.profile?.phoneNumber,
        customerEmail: authState.user?.email ?? authState.profile?.email,
      );

      if (result.isSuccess && result.paymentId != null) {
        final verified = await repository.verifyPayment(
          paymentId: result.paymentId!,
          orderId: result.orderId ?? order.orderId,
          signature: result.signature,
        );

        final finalResult = verified
            ? result
            : const PaymentResult(
                status: PaymentStatus.failed,
                errorMessage: 'Payment verification failed. Contact support.',
              );
        state = state.copyWith(isProcessing: false, lastResult: finalResult);
        return finalResult;
      }

      state = state.copyWith(isProcessing: false, lastResult: result);
      return result;
    } catch (e) {
      final failed = PaymentResult(
        status: PaymentStatus.failed,
        errorMessage: 'Could not start payment. Please try again.',
      );
      state = state.copyWith(isProcessing: false, lastResult: failed);
      return failed;
    }
  }
}

final paymentProvider = NotifierProvider<PaymentNotifier, PaymentState>(
  PaymentNotifier.new,
);
