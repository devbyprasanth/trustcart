import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:trustcart/features/cart/presentation/widgets/cart_summary_card.dart';
import 'package:trustcart/features/navigation/presentation/providers/navigation_provider.dart';

/// Responsive shopping cart page.
class CartPage extends ConsumerWidget {
  const CartPage({super.key, this.isTab = false});

  final bool isTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clearCart(),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 72,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your cart is empty',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explore our catalog and add your favorite items.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () {
                        if (isTab) {
                          ref
                              .read(selectedTabProvider.notifier)
                              .select(AppTab.home);
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      child: const Text('Browse Products'),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: Breakpoints.maxContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final padding =
                        horizontalPaddingForWidth(constraints.maxWidth);
                    final isWide = constraints.maxWidth >= 840;

                    if (isWide) {
                      return Padding(
                        padding: EdgeInsets.all(padding),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: ListView.separated(
                                itemCount: cart.items.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) => CartItemTile(
                                  item: cart.items[index],
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            const Expanded(
                              flex: 1,
                              child: CartSummaryCard(),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView(
                      padding: EdgeInsets.all(padding),
                      children: [
                        ...cart.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CartItemTile(item: item),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const CartSummaryCard(),
                      ],
                    );
                  },
                ),
              ),
            ),
    );
  }
}
