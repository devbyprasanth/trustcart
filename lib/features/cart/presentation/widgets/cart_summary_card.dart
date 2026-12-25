import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/core/utils/currency_formatter.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/navigation/presentation/providers/navigation_provider.dart';

/// Displays cart totals and checkout action.
class CartSummaryCard extends ConsumerWidget {
  const CartSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cart = ref.watch(cartProvider);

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
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: cart.items.isEmpty
                  ? null
                  : () => _handleCheckout(context, ref, cart.total),
              icon: const Icon(Icons.lock_outline_rounded),
              label: const Text('Proceed to Checkout'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCheckout(
    BuildContext context,
    WidgetRef ref,
    double total,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: Colors.green,
          size: 48,
        ),
        title: const Text('Order Placed!'),
        content: Text(
          'Thank you for shopping with TrustCart. '
          'Your order of ${formatInr(total)} has been confirmed.',
        ),
        actions: [
          FilledButton(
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
        ],
      ),
    );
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
