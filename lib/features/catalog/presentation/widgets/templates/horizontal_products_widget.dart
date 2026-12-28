import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/features/catalog/domain/entities/home_widget_section.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';
import 'package:trustcart/features/catalog/presentation/widgets/product_card.dart';

/// Template widget for displaying a horizontal list of products.
///
/// Usage:
/// ```dart
/// HorizontalProductsWidget(data: catalog.widgets['W1']!)
/// ```
class HorizontalProductsWidget extends StatelessWidget {
  const HorizontalProductsWidget({
    super.key,
    required this.data,
    required this.padding,
    required this.maxWidth,
  });

  final HomeWidgetSection data;
  final double padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (data.products.isEmpty) return const SizedBox.shrink();

    final isDesktop = maxWidth >= Breakpoints.tablet;
    final isTablet =
        maxWidth >= Breakpoints.mobile && maxWidth < Breakpoints.tablet;

    final cardWidth = isDesktop
        ? 216.0
        : isTablet
        ? 190.0
        : 162.0;
    final cardHeight = cardWidth / 0.62;

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: Row(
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
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _ProductSectionPage(
                        title: data.title,
                        products: data.products,
                      ),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryPurple,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right_rounded, size: 17),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: padding),
            itemCount: data.products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, index) => SizedBox(
              width: cardWidth,
              child: ProductCard(product: data.products[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductSectionPage extends StatelessWidget {
  const _ProductSectionPage({required this.title, required this.products});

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
