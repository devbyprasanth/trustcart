import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/core/widgets/shimmer_box.dart';

/// Skeleton placeholder matching the Home page (banner + chips + product grid).
class HomeCatalogSkeleton extends StatelessWidget {
  const HomeCatalogSkeleton({
    super.key,
    required this.maxWidth,
    required this.padding,
    required this.columns,
    required this.isWide,
  });

  final double maxWidth;
  final double padding;
  final int columns;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Promo banner skeleton (matches 2 side-by-side cards on desktop)
        Padding(
          padding: EdgeInsets.fromLTRB(padding, 16, padding, 16),
          child: maxWidth >= Breakpoints.tablet
              ? Row(
                  children: [
                    Expanded(
                      child: ShimmerBox(
                        height: 240,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ShimmerBox(
                        height: 240,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ],
                )
              : ShimmerBox(
                  height: isWide ? 220 : 168,
                  borderRadius: BorderRadius.circular(20),
                ),
        ),
        // Category chips skeleton row
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: padding),
            itemCount: 5,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) => ShimmerBox(
              width: index == 0 ? 64 : 96,
              height: 40,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ProductGridSkeleton(
          maxWidth: maxWidth,
          padding: isWide ? padding : 12,
          columns: columns,
          isWide: isWide,
          shrinkWrap: true,
        ),
      ],
    );
  }
}

/// Responsive skeleton grid matching [ProductCard].
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({
    super.key,
    this.maxWidth,
    this.padding,
    this.columns,
    this.isWide,
    this.itemCount = 6,
    this.shrinkWrap = false,
  });

  final double? maxWidth;
  final double? padding;
  final int? columns;
  final bool? isWide;
  final int itemCount;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = maxWidth ?? constraints.maxWidth;
        final effectiveWide = isWide ?? (effectiveWidth >= Breakpoints.mobile);
        final effectivePadding =
            padding ??
            (effectiveWide ? horizontalPaddingForWidth(effectiveWidth) : 12);
        final effectiveColumns = columns ?? gridColumnsForWidth(effectiveWidth);

        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
          padding: EdgeInsets.fromLTRB(
            effectivePadding,
            shrinkWrap ? 0 : effectivePadding,
            effectivePadding,
            32,
          ),
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: effectiveColumns,
            mainAxisSpacing: effectiveWide ? 16 : 12,
            crossAxisSpacing: effectiveWide ? 16 : 12,
            childAspectRatio: cardAspectRatioForWidth(effectiveWidth),
          ),
          itemBuilder: (_, _) => const _ProductCardSkeleton(),
        );
      },
    );
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: ShimmerBox()),
          Expanded(
            flex: 4,
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(
                        width: 60,
                        height: 10,
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                      SizedBox(height: 6),
                      ShimmerBox(
                        height: 12,
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                      SizedBox(height: 4),
                      ShimmerBox(
                        width: 90,
                        height: 12,
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                    ],
                  ),
                  ShimmerBox(
                    width: 72,
                    height: 16,
                    borderRadius: BorderRadius.all(Radius.circular(6)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Responsive skeleton grid matching [CategoriesPage].
class CategoriesGridSkeleton extends StatelessWidget {
  const CategoriesGridSkeleton({super.key, this.itemCount = 9});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Breakpoints.maxContentWidth,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = horizontalPaddingForWidth(constraints.maxWidth);
            final columns = constraints.maxWidth >= Breakpoints.tablet
                ? 5
                : constraints.maxWidth >= Breakpoints.mobile
                ? 4
                : 3;

            return GridView.builder(
              padding: EdgeInsets.all(padding),
              itemCount: itemCount,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 16,
                crossAxisSpacing: 14,
                childAspectRatio: columns <= 3 ? 0.76 : 0.82,
              ),
              itemBuilder: (_, _) => const Padding(
                padding: EdgeInsets.all(4),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: ShimmerBox(shape: BoxShape.circle),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    ShimmerBox(
                      width: 64,
                      height: 12,
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
