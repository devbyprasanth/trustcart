import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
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
    final isTabActive = !isTab || ref.watch(selectedTabProvider) == AppTab.cart;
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
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RepaintBoundary(
                      child: Image.asset(
                        'assets/images/empty_cart.webp',
                        width: 230,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      )
                          .animate(
                            key: ValueKey(isTabActive),
                            autoPlay: isTabActive,
                            onPlay: isTabActive
                                ? (c) => c.repeat(reverse: true)
                                : null,
                          )
                          .moveY(
                            begin: 0,
                            end: -8,
                            duration: 1400.ms,
                            curve: Curves.easeInOutSine,
                          ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Your cart is empty',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Text(
                        'Looks like you haven\'t added anything yet. '
                        'Start exploring to fill it up!',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                          height: 1.45,
                        ),
                      ),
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
                    final padding = horizontalPaddingForWidth(
                      constraints.maxWidth,
                    );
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
                                itemBuilder: (_, index) =>
                                    CartItemTile(item: cart.items[index]),
                              ),
                            ),
                            const SizedBox(width: 24),
                            const Expanded(flex: 1, child: CartSummaryCard()),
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
