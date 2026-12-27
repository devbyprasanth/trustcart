import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/constants/payment_constants.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/core/utils/currency_formatter.dart';
import 'package:trustcart/core/widgets/app_loader.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/navigation/presentation/providers/navigation_provider.dart';
import 'package:trustcart/features/payment/presentation/providers/payment_provider.dart';

/// Displays cart totals and triggers Razorpay checkout.
class CartSummaryCard extends ConsumerWidget {
  const CartSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cart = ref.watch(cartProvider);
    final isProcessing = ref.watch(
      paymentProvider.select((s) => s.isProcessing),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Order Summary',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _SummaryRow(
              label: 'Subtotal (${cart.totalItems} items)',
              value: formatInr(cart.subtotal),
            ),
            const SizedBox(height: 10),
            _SummaryRow(
              label: 'Shipping',
              value: cart.shippingFee == 0
                  ? 'Free'
                  : formatInr(cart.shippingFee),
              valueColor: cart.shippingFee == 0 ? Colors.green.shade700 : null,
            ),
            if (cart.subtotal > 0 && cart.subtotal < 999) ...[
              const SizedBox(height: 8),
              Text(
                'Add ${formatInr(999 - cart.subtotal)} more for free shipping',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
            const Divider(height: 28),
            _SummaryRow(
              label: 'Total',
              value: formatInr(cart.total),
              isTotal: true,
            ),
            if (PaymentConstants.useDemoMode) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.science_outlined,
                      size: 16,
                      color: AppTheme.primaryPurple,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Razorpay Test Mode — no real money is charged',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: IgnorePointer(
                ignoring: isProcessing,
                child: FilledButton(
                  onPressed: cart.items.isEmpty
                      ? null
                      : () {
                          if (!isProcessing) {
                            _handleCheckout(context, ref, cart);
                          }
                        },
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isProcessing
                      ? const AppLoader.button()
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.lock_outline_rounded, size: 19),
                            SizedBox(width: 8),
                            Text(
                              'Proceed to Checkout',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCheckout(
    BuildContext context,
    WidgetRef ref,
    CartState cart,
  ) async {
    final result = await ref.read(paymentProvider.notifier).payWithRazorpay(
          amount: cart.total,
          items: cart.items,
        );

    if (!context.mounted) return;

    if (result.isSuccess) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: Colors.green,
            size: 52,
          ),
          title: const Text(
            'Payment Successful!',
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Your order of ${formatInr(cart.total)} has been confirmed.',
                textAlign: TextAlign.center,
              ),
              if (result.paymentId != null && result.paymentId!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Text(
                    'Payment ID: ${result.paymentId}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  ref.read(cartProvider.notifier).clearCart();
                  Navigator.of(dialogContext).pop();
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    ref.read(selectedTabProvider.notifier).select(AppTab.home);
                  }
                },
                child: const Text('Continue Shopping'),
              ),
            ),
          ],
        ),
      );
      return;
    }

    final message = result.errorMessage;
    if (message != null && message.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 3),
          ),
        );
    }
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isTotal
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          value,
          style: style?.copyWith(
            color: valueColor ??
                (isTotal ? theme.colorScheme.primary : Colors.black87),
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
