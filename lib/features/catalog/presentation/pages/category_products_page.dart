import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/widgets/skeleton_loaders.dart';
import 'package:trustcart/features/cart/presentation/pages/cart_page.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/catalog/domain/entities/category.dart';
import 'package:trustcart/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:trustcart/features/catalog/presentation/widgets/product_card.dart';

/// Displays only the product list for a selected category, with the
/// category name shown in the top AppBar.
class CategoryProductsPage extends ConsumerWidget {
  const CategoryProductsPage({super.key, required this.category});

  final Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(catalogProvider);
    final cartCount = ref.watch(cartProvider.select((s) => s.totalItems));

    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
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
      body: catalogAsync.when(
        loading: () => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: Breakpoints.maxContentWidth,
            ),
            child: const ProductGridSkeleton(),
          ),
        ),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (catalog) {
          final products = catalog.products
              .where((p) => p.categoryId == category.id)
              .toList();

          if (products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 56,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No products in ${category.name} yet',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: Breakpoints.maxContentWidth,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final padding = horizontalPaddingForWidth(
                    constraints.maxWidth,
                  );
                  final columns = gridColumnsForWidth(constraints.maxWidth);

                  final isWide = constraints.maxWidth >= Breakpoints.mobile;

                  return RefreshIndicator(
                    color: Theme.of(context).colorScheme.primary,
                    backgroundColor: Colors.white,
                    onRefresh: () => ref.refresh(catalogProvider.future),
                    child: GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(isWide ? padding : 12),
                    itemCount: products.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: isWide ? 16 : 12,
                      crossAxisSpacing: isWide ? 16 : 12,
                      childAspectRatio: cardAspectRatioForWidth(
                        constraints.maxWidth,
                      ),
                    ),
                    itemBuilder: (_, index) =>
                        ProductCard(product: products[index]),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
