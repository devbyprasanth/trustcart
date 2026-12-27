import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/core/utils/currency_formatter.dart';
import 'package:trustcart/features/cart/presentation/pages/cart_page.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';
import 'package:trustcart/features/catalog/presentation/widgets/product_image_carousel.dart';
import 'package:trustcart/features/wishlist/presentation/providers/wishlist_provider.dart';

/// Clean, modern responsive product detail screen.
class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  void _addToCart() {
    ref.read(cartProvider.notifier).addToCart(widget.product);
  }

  void _goToCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartPage()),
    );
  }

  void _toggleWishlist() {
    ref.read(wishlistProvider.notifier).toggle(widget.product);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final cartCount = ref.watch(cartProvider.select((s) => s.totalItems));
    final isInCart = ref.watch(
      cartProvider.select((s) => s.containsProduct(product.id)),
    );
    final isWishlisted = ref.watch(
      wishlistProvider.select((list) => list.any((p) => p.id == product.id)),
    );

    final wishlistOverlay = Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: _toggleWishlist,
        tooltip: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
        icon: Icon(
          isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isWishlisted ? AppTheme.badgeCrimson : AppTheme.textMuted,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        title: Text(product.brand),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const CartPage()),
                );
              },
              tooltip: 'Shopping Cart',
              icon: Badge.count(
                count: cartCount,
                isLabelVisible: cartCount > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
        ],
      ),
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
                        child: _GalleryCard(
                          aspectRatio: 1,
                          images: product.galleryImages,
                          overlay: wishlistOverlay,
                          title: product.title,
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        child: _ProductDetailsBody(
                          product: product,
                          isInCart: isInCart,
                          onAddToCart: _addToCart,
                          onGoToCart: _goToCart,
                          showInlineButton: true,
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
                      padding: EdgeInsets.fromLTRB(padding, 14, padding, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _GalleryCard(
                            aspectRatio: 1.08,
                            images: product.galleryImages,
                            overlay: wishlistOverlay,
                            title: product.title,
                          ),
                          const SizedBox(height: 16),
                          _ProductDetailsBody(
                            product: product,
                            isInCart: isInCart,
                            onAddToCart: _addToCart,
                            onGoToCart: _goToCart,
                            showInlineButton: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                  _BottomCartBar(
                    product: product,
                    isInCart: isInCart,
                    onAddToCart: _addToCart,
                    onGoToCart: _goToCart,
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

class _GalleryCard extends StatelessWidget {
  const _GalleryCard({
    required this.aspectRatio,
    required this.images,
    required this.overlay,
    required this.title,
  });

  final double aspectRatio;
  final List<String> images;
  final Widget overlay;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ProductImageCarousel(
          images: images,
          topRightOverlay: overlay,
          viewerTitle: title,
        ),
      ),
    );
  }
}

class _BottomCartBar extends StatelessWidget {
  const _BottomCartBar({
    required this.product,
    required this.isInCart,
    required this.onAddToCart,
    required this.onGoToCart,
  });

  final Product product;
  final bool isInCart;
  final VoidCallback onAddToCart;
  final VoidCallback onGoToCart;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppTheme.borderSubtle)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: _CartActionButton(
              product: product,
              isInCart: isInCart,
              onAddToCart: onAddToCart,
              onGoToCart: onGoToCart,
            ),
          ),
        ),
      ),
    );
  }
}

class _CartActionButton extends StatelessWidget {
  const _CartActionButton({
    required this.product,
    required this.isInCart,
    required this.onAddToCart,
    required this.onGoToCart,
  });

  final Product product;
  final bool isInCart;
  final VoidCallback onAddToCart;
  final VoidCallback onGoToCart;

  @override
  Widget build(BuildContext context) {
    if (!product.inStock) {
      return FilledButton.icon(
        onPressed: null,
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(Icons.remove_shopping_cart_outlined, size: 20),
        label: const Text(
          'Out of Stock',
          style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      );
    }

    return FilledButton.icon(
      onPressed: isInCart ? onGoToCart : onAddToCart,
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: Icon(
        isInCart
            ? Icons.shopping_cart_checkout_rounded
            : Icons.add_shopping_cart_rounded,
        size: 20,
      ),
      label: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          isInCart
              ? 'Go to Cart'
              : 'Add to Cart  •  ${formatInr(product.price)}',
          key: ValueKey(isInCart),
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ProductDetailsBody extends StatelessWidget {
  const _ProductDetailsBody({
    required this.product,
    required this.isInCart,
    required this.onAddToCart,
    required this.onGoToCart,
    required this.showInlineButton,
  });

  final Product product;
  final bool isInCart;
  final VoidCallback onAddToCart;
  final VoidCallback onGoToCart;
  final bool showInlineButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      product.brand,
                      style: const TextStyle(
                        color: AppTheme.primaryPurple,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (product.badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        product.badge!,
                        style: const TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (product.sku.isNotEmpty)
                    Text(
                      'SKU: ${product.sku}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                product.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.3,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade700,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${product.reviewCount} ratings',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (product.inStock
                                  ? Colors.green.shade700
                                  : AppTheme.badgeCrimson)
                              .withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      product.inStock ? 'In Stock' : 'Out of Stock',
                      style: TextStyle(
                        color: product.inStock
                            ? Colors.green.shade700
                            : AppTheme.badgeCrimson,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          formatInr(product.price),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryPurple,
                            letterSpacing: -0.4,
                          ),
                        ),
                        if (product.hasDiscount) ...[
                          Text(
                            formatInr(product.originalPrice!),
                            style: theme.textTheme.titleSmall?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade700.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${product.discountPercent}% OFF',
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Inclusive of all taxes',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (showInlineButton) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: _CartActionButton(
                    product: product,
                    isInCart: isInCart,
                    onAddToCart: onAddToCart,
                    onGoToCart: onGoToCart,
                  ),
                ),
              ],
            ],
          ),
        ).animate().fadeIn(duration: 280.ms).slideY(begin: 0.04, end: 0),
        const SizedBox(height: 14),
        _TrustStrip(product: product)
            .animate()
            .fadeIn(delay: 60.ms, duration: 280.ms),
        if (product.highlights.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Highlights',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...product.highlights.map(
                  (point) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: AppTheme.primaryPurple,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            point,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Product Description',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        if (product.specifications.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SectionCard(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Text(
                    'Specifications',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...product.specifications.entries.toList().asMap().entries.map((
                  indexed,
                ) {
                  final isEven = indexed.key.isEven;
                  final entry = indexed.value;
                  return ColoredBox(
                    color: isEven ? AppTheme.surfaceLight : Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              entry.key,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: Text(
                              entry.value,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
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
    return _SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: _TrustItem(
              icon: Icons.local_shipping_outlined,
              label: product.deliveryInfo,
            ),
          ),
          const SizedBox(
            height: 44,
            child: VerticalDivider(width: 1, color: AppTheme.borderSubtle),
          ),
          Expanded(
            child: _TrustItem(
              icon: Icons.autorenew_rounded,
              label: product.returnPolicy,
            ),
          ),
          const SizedBox(
            height: 44,
            child: VerticalDivider(width: 1, color: AppTheme.borderSubtle),
          ),
          Expanded(
            child: _TrustItem(
              icon: Icons.verified_user_outlined,
              label: product.warranty,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.primaryPurple.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: AppTheme.primaryPurple),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
