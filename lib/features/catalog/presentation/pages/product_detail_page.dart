import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/utils/currency_formatter.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';
import 'package:trustcart/features/catalog/presentation/widgets/product_image_carousel.dart';
import 'package:trustcart/features/wishlist/presentation/providers/wishlist_provider.dart';

/// Responsive product detail screen with full product info and wishlist toggle.
class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({
    super.key,
    required this.product,
  });

  final Product product;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  int _quantity = 1;

  void _addToCart() {
    ref.read(cartProvider.notifier).addToCart(
          widget.product,
          quantity: _quantity,
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Added $_quantity x ${widget.product.title} to cart',
          ),
        ),
      );
  }

  void _toggleWishlist() {
    final added = ref.read(wishlistProvider.notifier).toggle(widget.product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added ? 'Added to wishlist' : 'Removed from wishlist',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isWishlisted = ref.watch(
      wishlistProvider.select((list) => list.any((p) => p.id == product.id)),
    );

    final wishlistOverlay = Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        onPressed: _toggleWishlist,
        tooltip: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
        icon: Icon(
          isWishlisted
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          color: isWishlisted ? Colors.red : Colors.grey.shade700,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(product.brand)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: Breakpoints.maxContentWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final padding = horizontalPaddingForWidth(constraints.maxWidth);
              final isWide = constraints.maxWidth >= 768;

              if (isWide) {
                return SingleChildScrollView(
                  padding: EdgeInsets.all(padding),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: ProductImageCarousel(
                            images: product.galleryImages,
                            topRightOverlay: wishlistOverlay,
                          ),
                        ),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        child: _ProductDetailsBody(
                          product: product,
                          quantity: _quantity,
                          isWishlisted: isWishlisted,
                          onQuantityChanged: (q) =>
                              setState(() => _quantity = q),
                          onAddToCart: _addToCart,
                          onToggleWishlist: _toggleWishlist,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(padding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AspectRatio(
                            aspectRatio: 1.15,
                            child: ProductImageCarousel(
                              images: product.galleryImages,
                              topRightOverlay: wishlistOverlay,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _ProductDetailsBody(
                            product: product,
                            quantity: _quantity,
                            isWishlisted: isWishlisted,
                            onQuantityChanged: (q) =>
                                setState(() => _quantity = q),
                            onAddToCart: _addToCart,
                            onToggleWishlist: _toggleWishlist,
                            showActionButtons: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: Row(
                        children: [
                          IconButton.outlined(
                            onPressed: _toggleWishlist,
                            tooltip: isWishlisted
                                ? 'Remove from wishlist'
                                : 'Add to wishlist',
                            icon: Icon(
                              isWishlisted
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isWishlisted ? Colors.red : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: product.inStock ? _addToCart : null,
                              icon:
                                  const Icon(Icons.add_shopping_cart_rounded),
                              label: Text(
                                'Add to Cart  •  ${formatInr(product.price * _quantity)}',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProductDetailsBody extends StatelessWidget {
  const _ProductDetailsBody({
    required this.product,
    required this.quantity,
    required this.isWishlisted,
    required this.onQuantityChanged,
    required this.onAddToCart,
    required this.onToggleWishlist,
    this.showActionButtons = true,
  });

  final Product product;
  final int quantity;
  final bool isWishlisted;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAddToCart;
  final VoidCallback onToggleWishlist;
  final bool showActionButtons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                product.brand,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (product.badge != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  product.badge!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (product.sku.isNotEmpty)
              Text(
                'SKU: ${product.sku}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          product.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade700,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(Icons.star_rounded, color: Colors.white, size: 14),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${product.reviewCount} Ratings & Reviews',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              product.inStock ? 'In Stock' : 'Out of Stock',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: product.inStock ? Colors.green.shade700 : Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              formatInr(product.price),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.primary,
              ),
            ),
            if (product.hasDiscount) ...[
              const SizedBox(width: 10),
              Text(
                formatInr(product.originalPrice!),
                style: theme.textTheme.titleMedium?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${product.discountPercent}% off',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Inclusive of all taxes',
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 18),
        _TrustStrip(product: product),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              'Quantity',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 16),
            IconButton.outlined(
              onPressed:
                  quantity > 1 ? () => onQuantityChanged(quantity - 1) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                '$quantity',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton.outlined(
              onPressed: () => onQuantityChanged(quantity + 1),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        if (showActionButtons) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: product.inStock ? onAddToCart : null,
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: Text(
                    'Add to Cart  •  ${formatInr(product.price * quantity)}',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: onToggleWishlist,
                icon: Icon(
                  isWishlisted
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isWishlisted ? Colors.red : null,
                ),
                label: Text(isWishlisted ? 'Wishlisted' : 'Wishlist'),
              ),
            ],
          ),
        ],
        if (product.highlights.isNotEmpty) ...[
          const Divider(height: 32),
          Text(
            'Highlights',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...product.highlights.map(
            (point) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      point,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade800,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const Divider(height: 32),
        Text(
          'Product Description',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),
        if (product.specifications.isNotEmpty) ...[
          const Divider(height: 32),
          Text(
            'Specifications',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: product.specifications.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          entry.key,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: Text(
                          entry.value,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class _TrustStrip extends StatelessWidget {
  const _TrustStrip({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: _TrustItem(
                icon: Icons.local_shipping_outlined,
                label: product.deliveryInfo,
              ),
            ),
            Expanded(
              child: _TrustItem(
                icon: Icons.autorenew_rounded,
                label: product.returnPolicy,
              ),
            ),
            Expanded(
              child: _TrustItem(
                icon: Icons.verified_user_outlined,
                label: product.warranty,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: theme.colorScheme.primary),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
