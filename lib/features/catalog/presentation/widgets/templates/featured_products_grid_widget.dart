import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/core/utils/currency_formatter.dart';
import 'package:trustcart/core/widgets/premium_badge.dart';
import 'package:trustcart/features/catalog/domain/entities/home_widget_section.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';
import 'package:trustcart/features/catalog/presentation/pages/product_detail_page.dart';
import 'package:trustcart/features/catalog/presentation/widgets/product_card.dart';
import 'package:trustcart/features/catalog/presentation/widgets/product_image.dart';

/// Second product template: a self-contained tinted container displaying
/// products in a crisp responsive deal grid (2×2 on mobile, 3 on tablet,
/// 4 on desktop).
///
/// Usage:
/// ```dart
/// FeaturedProductsGridWidget(data: catalog.widgets['W1']!)
/// ```
class FeaturedProductsGridWidget extends StatelessWidget {
  const FeaturedProductsGridWidget({
    super.key,
    required this.data,
    required this.padding,
    required this.maxWidth,
  });

  final HomeWidgetSection data;
  final double padding;
  final double maxWidth;

  ({List<Color> gradient, Color border, Color accent, Color badge}) _themeFor(
    String position,
  ) {
    return switch (position.toUpperCase()) {
      'W1' => (
        gradient: const [Color(0xFFFFE4E6), Color(0xFFFFF7ED)],
        border: const Color(0xFFFECDD3),
        accent: const Color(0xFFE11D48),
        badge: const Color(0xFFE11D48),
      ),
      'W5' => (
        gradient: const [Color(0xFFECFDF5), Color(0xFFF0FDFA)],
        border: const Color(0xFFA7F3D0),
        accent: const Color(0xFF059669),
        badge: const Color(0xFF059669),
      ),
      'W8' => (
        gradient: const [Color(0xFFEEF2FF), Color(0xFFF5F3FF)],
        border: const Color(0xFFC7D2FE),
        accent: AppTheme.primaryPurple,
        badge: AppTheme.primaryPurple,
      ),
      _ => (
        gradient: [
          AppTheme.primaryPurple.withValues(alpha: 0.08),
          const Color(0xFFFDF2F8),
        ],
        border: AppTheme.primaryPurple.withValues(alpha: 0.14),
        accent: AppTheme.primaryPurple,
        badge: const Color(0xFFE11D48),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (data.products.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final sectionTheme = _themeFor(data.position);
    final isDesktop = maxWidth >= Breakpoints.tablet;
    final isTablet =
        maxWidth >= Breakpoints.mobile && maxWidth < Breakpoints.tablet;
    final columns = isDesktop
        ? 4
        : isTablet
        ? 3
        : 2;
    final previewItems = data.products.take(
      isDesktop
          ? 4
          : isTablet
          ? 6
          : 4,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: sectionTheme.gradient,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: sectionTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      if (data.description.isNotEmpty)
                        Text(
                          data.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: sectionTheme.accent,
                  borderRadius: BorderRadius.circular(99),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _GridSectionProductsPage(
                            title: data.title,
                            products: data.products,
                          ),
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'See All',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: previewItems.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: isDesktop ? 0.80 : 0.76,
              ),
              itemBuilder: (_, index) => _CompactDealTile(
                product: previewItems.elementAt(index),
                accentColor: sectionTheme.accent,
                badgeColor: sectionTheme.badge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactDealTile extends StatelessWidget {
  const _CompactDealTile({
    required this.product,
    required this.accentColor,
    required this.badgeColor,
  });

  final Product product;
  final Color accentColor;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProductDetailPage(product: product),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProductImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.cover,
                      ),
                      if (product.hasDiscount)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: PremiumBadge(
                            label: '${product.discountPercent}% OFF',
                            colors: [
                              Color.lerp(badgeColor, Colors.black, 0.24)!,
                              badgeColor,
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    formatInr(product.price),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                      fontSize: 13.5,
                    ),
                  ),
                  if (product.hasDiscount) ...[
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        formatInr(product.originalPrice!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey.shade500,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridSectionProductsPage extends StatelessWidget {
  const _GridSectionProductsPage({required this.title, required this.products});

  final String title;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: Breakpoints.maxContentWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isWide = width >= Breakpoints.mobile;
              final pagePadding = isWide
                  ? horizontalPaddingForWidth(width)
                  : 12.0;
              final columns = gridColumnsForWidth(width);

              return GridView.builder(
                padding: EdgeInsets.fromLTRB(pagePadding, 16, pagePadding, 32),
                itemCount: products.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: isWide ? 16 : 12,
                  crossAxisSpacing: isWide ? 16 : 12,
                  childAspectRatio: cardAspectRatioForWidth(width),
                ),
                itemBuilder: (_, index) =>
                    ProductCard(product: products[index]),
              );
            },
          ),
        ),
      ),
    );
  }
}
