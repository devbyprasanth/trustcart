import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/widgets/shimmer_box.dart';
import 'package:trustcart/core/widgets/skeleton_loaders.dart';
import 'package:trustcart/features/catalog/presentation/pages/category_products_page.dart';
import 'package:trustcart/features/catalog/presentation/providers/catalog_providers.dart';

/// Responsive category browser page.
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  IconData _iconForName(String iconName) {
    return switch (iconName) {
      'devices' => Icons.devices_outlined,
      'checkroom' => Icons.checkroom_outlined,
      'chair' => Icons.chair_outlined,
      'watch' => Icons.watch_outlined,
      'spa' => Icons.spa_outlined,
      'sports_soccer' => Icons.sports_soccer_outlined,
      'menu_book' => Icons.menu_book_outlined,
      'local_grocery_store' => Icons.local_grocery_store_outlined,
      'toys' => Icons.toys_outlined,
      'pets' => Icons.pets_outlined,
      'laptop_mac' => Icons.laptop_mac_outlined,
      'smartphone' => Icons.smartphone_outlined,
      'headphones' => Icons.headphones_outlined,
      'directions_run' => Icons.directions_run_outlined,
      'kitchen' => Icons.kitchen_outlined,
      'weekend' => Icons.weekend_outlined,
      'sports_esports' => Icons.sports_esports_outlined,
      'health_and_safety' => Icons.health_and_safety_outlined,
      'directions_car' => Icons.directions_car_outlined,
      _ => Icons.apps_rounded,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(catalogProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: catalogAsync.when(
        loading: () => const CategoriesGridSkeleton(),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (catalog) {
          final categories = catalog.categories
              .where((c) => c.id != 'all')
              .toList();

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
                  final columns = constraints.maxWidth >= Breakpoints.tablet
                      ? 5
                      : constraints.maxWidth >= Breakpoints.mobile
                      ? 4
                      : 3;

                  return RefreshIndicator(
                    color: colorScheme.primary,
                    backgroundColor: Colors.white,
                    onRefresh: () => ref.refresh(catalogProvider.future),
                    child: GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(padding),
                      itemCount: categories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 14,
                        childAspectRatio: columns <= 3 ? 0.76 : 0.82,
                      ),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected = category.id == selectedCategory;

                        return Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      CategoryProductsPage(category: category),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Center(
                                      child: AspectRatio(
                                        aspectRatio: 1,
                                        child: Container(
                                          foregroundDecoration: isSelected
                                              ? BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: colorScheme.primary,
                                                    width: 2.5,
                                                  ),
                                                )
                                              : null,
                                          child: ClipOval(
                                            child: category.imageUrl.isNotEmpty
                                                ? (category.isNetworkImage
                                                      ? Image.network(
                                                          category.imageUrl,
                                                          fit: BoxFit.cover,
                                                          width:
                                                              double.infinity,
                                                          height:
                                                              double.infinity,
                                                          loadingBuilder:
                                                              (
                                                                _,
                                                                child,
                                                                progress,
                                                              ) {
                                                                if (progress ==
                                                                    null) {
                                                                  return child;
                                                                }
                                                                return const ShimmerBox(
                                                                  shape: BoxShape
                                                                      .circle,
                                                                );
                                                              },
                                                          errorBuilder: (_, _, _) =>
                                                              _CategoryFallbackIcon(
                                                                icon:
                                                                    _iconForName(
                                                                      category
                                                                          .icon,
                                                                    ),
                                                              ),
                                                        )
                                                      : Image.asset(
                                                          category.imageUrl,
                                                          fit: BoxFit.cover,
                                                          width:
                                                              double.infinity,
                                                          height:
                                                              double.infinity,
                                                        ))
                                                : _CategoryFallbackIcon(
                                                    icon: _iconForName(
                                                      category.icon,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    category.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? colorScheme.primary
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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

class _CategoryFallbackIcon extends StatelessWidget {
  const _CategoryFallbackIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.primary.withValues(alpha: 0.08),
      ),
      child: Center(child: Icon(icon, size: 32, color: colorScheme.primary)),
    );
  }
}
