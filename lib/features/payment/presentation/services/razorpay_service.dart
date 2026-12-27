import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/constants/payment_constants.dart';
import 'package:trustcart/features/payment/domain/entities/payment_result.dart';

/// Thin wrapper around `razorpay_flutter` exposing a Future-based checkout API.
class RazorpayService {
  Razorpay? _razorpay;
  Completer<PaymentResult>? _pendingCompleter;

  void _ensureInitialized() {
    if (_razorpay != null) return;
    final razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _razorpay = razorpay;
  }

  /// Opens Razorpay checkout and resolves once the user completes or exits it.
  Future<PaymentResult> openCheckout({
    required PaymentOrder order,
    required String description,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
  }) {
    _ensureInitialized();

    // Resolve any stale checkout request safely.
    if (_pendingCompleter != null && !_pendingCompleter!.isCompleted) {
      _pendingCompleter!.complete(
        const PaymentResult(status: PaymentStatus.cancelled),
      );
    }

    final completer = Completer<PaymentResult>();
    _pendingCompleter = completer;

    final prefill = <String, dynamic>{
      if (customerName != null && customerName.trim().isNotEmpty)
        'name': customerName.trim(),
      if (customerPhone != null && customerPhone.trim().isNotEmpty)
        'contact': customerPhone.trim(),
      if (customerEmail != null && customerEmail.trim().isNotEmpty)
        'email': customerEmail.trim(),
    };

    final options = <String, dynamic>{
      'key': PaymentConstants.razorpayKeyId,
      'amount': order.amountInPaise,
      'currency': order.currency,
      'name': ApiConstants.appName,
      'description': description,
      if (order.orderId != null && order.orderId!.isNotEmpty)
        'order_id': order.orderId,
      if (prefill.isNotEmpty) 'prefill': prefill,
      'theme': const {'color': PaymentConstants.checkoutThemeHex},
    };

    try {
      _razorpay!.open(options);
    } catch (e) {
      if (!completer.isCompleted) {
        completer.complete(
          PaymentResult(
            status: PaymentStatus.failed,
            errorMessage: 'Unable to open Razorpay checkout: $e',
          ),
        );
      }
    }

    return completer.future;
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    final completer = _pendingCompleter;
    if (completer == null || completer.isCompleted) return;
    completer.complete(
      PaymentResult(
        status: PaymentStatus.success,
        paymentId: response.paymentId,
        orderId: response.orderId,
        signature: response.signature,
      ),
    );
  }

  void _handleError(PaymentFailureResponse response) {
    final completer = _pendingCompleter;
    if (completer == null || completer.isCompleted) return;

    final isCancelled = response.code == Razorpay.PAYMENT_CANCELLED;
    completer.complete(
      PaymentResult(
        status: isCancelled ? PaymentStatus.cancelled : PaymentStatus.failed,
        errorMessage: isCancelled
            ? 'Payment cancelled.'
            : (response.message?.trim().isNotEmpty ?? false)
                ? response.message!.trim()
                : 'Payment failed. Please try again.',
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    final completer = _pendingCompleter;
    if (completer == null || completer.isCompleted) return;
    completer.complete(
      PaymentResult(
        status: PaymentStatus.cancelled,
        externalWallet: response.walletName,
        errorMessage: response.walletName != null
            ? 'Redirected to ${response.walletName}.'
            : 'Redirected to external wallet.',
      ),
    );
  }

  void dispose() {
    _razorpay?.clear();
    _razorpay = null;
  }
}
