import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/features/catalog/domain/entities/category.dart';
import 'package:trustcart/features/catalog/presentation/providers/catalog_providers.dart';

/// Horizontal scrollable category filter chips.
class CategoryChips extends ConsumerWidget {
  const CategoryChips({
    super.key,
    required this.categories,
  });

  final List<Category> categories;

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
    final selectedId = ref.watch(selectedCategoryProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category.id == selectedId;

          return FilterChip(
            selected: isSelected,
            avatar: Icon(
              _iconForName(category.icon),
              size: 18,
              color: isSelected ? Colors.white : colorScheme.primary,
            ),
            label: Text(category.name),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : colorScheme.onSurface,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
            selectedColor: colorScheme.primary,
            backgroundColor: Colors.white,
            checkmarkColor: Colors.white,
            showCheckmark: false,
            side: BorderSide(
              color: isSelected ? colorScheme.primary : Colors.grey.shade300,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            onSelected: (_) {
              ref.read(selectedCategoryProvider.notifier).select(category.id);
            },
          );
        },
      ),
    );
  }
}
