import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/widgets/skeleton_loaders.dart';
import 'package:trustcart/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:trustcart/features/catalog/presentation/widgets/category_chips.dart';
import 'package:trustcart/features/catalog/presentation/widgets/product_card.dart';
import 'package:trustcart/features/catalog/presentation/widgets/promo_banner_carousel.dart';
import 'package:trustcart/features/catalog/presentation/widgets/templates/category_widget.dart';
import 'package:trustcart/features/catalog/presentation/widgets/templates/featured_products_grid_widget.dart';
import 'package:trustcart/features/catalog/presentation/widgets/templates/horizontal_products_widget.dart';
import 'package:trustcart/features/notifications/presentation/pages/notifications_page.dart';
import 'package:trustcart/features/notifications/presentation/providers/notification_provider.dart';

/// Main responsive storefront page for TrustCart.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(catalogProvider);
    final filteredProductsAsync = ref.watch(filteredProductsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final searchQuery = ref.watch(searchQueryProvider).trim();
    final showCuratedSections =
        selectedCategory == 'all' && searchQuery.isEmpty;
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final isWide = !ResponsiveLayout.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.webp',
              width: 34,
              height: 34,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Text(
              ApiConstants.appName,
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            if (isWide) ...[
              const SizedBox(width: 24),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: _SearchField(controller: _searchController),
                ),
              ),
            ],
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsPage(),
                  ),
                );
              },
              tooltip: 'Notifications',
              icon: Badge.count(
                count: unreadCount,
                isLabelVisible: unreadCount > 0,
                child: const Icon(Icons.notifications_outlined),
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
              final columns = gridColumnsForWidth(constraints.maxWidth);

              return RefreshIndicator(
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: Colors.white,
                onRefresh: () => ref.refresh(catalogProvider.future),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (!isWide)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(padding, 12, padding, 4),
                          child: _SearchField(controller: _searchController),
                        ),
                      ),
                    catalogAsync.when(
                      loading: () => SliverToBoxAdapter(
                        child: HomeCatalogSkeleton(
                          maxWidth: constraints.maxWidth,
                          padding: padding,
                          columns: columns,
                          isWide: isWide,
                        ),
                      ),
                      error: (error, _) => SliverFillRemaining(
                        hasScrollBody: false,
                        child: _ErrorView(
                          message: error.toString(),
                          onRetry: () => ref.invalidate(catalogProvider),
                        ),
                      ),
                      data: (catalog) => SliverMainAxisGroup(
                        slivers: [
                          if (catalog.banners.isNotEmpty)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: PromoBannerCarousel(
                                  banners: catalog.banners,
                                ),
                              ),
                            ),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _StickyCategoryHeaderDelegate(
                              padding: padding,
                              backgroundColor: Theme.of(context)
                                  .scaffoldBackgroundColor,
                              child: CategoryChips(
                                categories: catalog.categories.take(5).toList(),
                              ),
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 8)),
                          if (showCuratedSections && catalog.widgets.isNotEmpty)
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final entry
                                      in catalog.widgets.entries) ...[
                                    if (entry.value.widgetType == 'product')
                                      HorizontalProductsWidget(
                                        data: entry.value,
                                        padding: isWide ? padding : 12,
                                        maxWidth: constraints.maxWidth,
                                      )
                                    else if (entry.value.widgetType ==
                                        'product_grid')
                                      FeaturedProductsGridWidget(
                                        data: entry.value,
                                        padding: isWide ? padding : 12,
                                        maxWidth: constraints.maxWidth,
                                      )
                                    else if (entry.value.widgetType ==
                                        'category')
                                      CategoryWidget(
                                        data: entry.value,
                                        padding: isWide ? padding : 12,
                                      ),
                                    const SizedBox(height: 20),
                                  ],
                                  const SizedBox(height: 8),
                                ],
                              ),
                            )
                          else
                            filteredProductsAsync.when(
                              loading: () => SliverToBoxAdapter(
                                child: ProductGridSkeleton(
                                  maxWidth: constraints.maxWidth,
                                  padding: isWide ? padding : 12,
                                  columns: columns,
                                  isWide: isWide,
                                  shrinkWrap: true,
                                ),
                              ),
                              error: (error, _) => SliverFillRemaining(
                                hasScrollBody: false,
                                child: _ErrorView(
                                  message: error.toString(),
                                  onRetry: () =>
                                      ref.invalidate(catalogProvider),
                                ),
                              ),
                              data: (products) {
                                if (products.isEmpty) {
                                  return SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.search_off_rounded,
                                            size: 56,
                                            color: Colors.grey.shade400,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'No matching products found',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                return SliverPadding(
                                  padding: EdgeInsets.fromLTRB(
                                    isWide ? padding : 12,
                                    0,
                                    isWide ? padding : 12,
                                    32,
                                  ),
                                  sliver: SliverGrid(
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) =>
                                          ProductCard(product: products[index]),
                                      childCount: products.length,
                                    ),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: columns,
                                          mainAxisSpacing: isWide ? 16 : 12,
                                          crossAxisSpacing: isWide ? 16 : 12,
                                          childAspectRatio:
                                              cardAspectRatioForWidth(
                                                constraints.maxWidth,
                                              ),
                                        ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SearchField extends ConsumerWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);

    return TextField(
      controller: controller,
      onChanged: (value) =>
          ref.read(searchQueryProvider.notifier).update(value),
      decoration: InputDecoration(
        hintText: 'Search products...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: query.isNotEmpty
            ? IconButton(
                onPressed: () {
                  controller.clear();
                  ref.read(searchQueryProvider.notifier).clear();
                },
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
    );
  }
}

class _StickyCategoryHeaderDelegate extends SliverPersistentHeaderDelegate {
  _StickyCategoryHeaderDelegate({
    required this.padding,
    required this.backgroundColor,
    required this.child,
  });

  final double padding;
  final Color backgroundColor;
  final Widget child;

  static const double _height = 60;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: overlapsContent || shrinkOffset > 0
            ? Border(bottom: BorderSide(color: Colors.grey.shade200))
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: padding, vertical: 8),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyCategoryHeaderDelegate oldDelegate) =>
      padding != oldDelegate.padding ||
      backgroundColor != oldDelegate.backgroundColor ||
      child != oldDelegate.child;
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(
            'Unable to load catalog',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
