import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/core/widgets/shimmer_box.dart';
import 'package:trustcart/features/catalog/domain/entities/home_widget_section.dart';
import 'package:trustcart/features/catalog/presentation/pages/category_products_page.dart';

/// Template widget for displaying a horizontal row of circular categories.
///
/// Usage:
/// ```dart
/// CategoryWidget(data: catalog.widgets['W3']!)
/// ```
class CategoryWidget extends StatelessWidget {
  const CategoryWidget({super.key, required this.data, required this.padding});

  final HomeWidgetSection data;
  final double padding;

  @override
  Widget build(BuildContext context) {
    if (data.categories.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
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
        const SizedBox(height: 12),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: padding),
            itemCount: data.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, index) {
              final category = data.categories[index];
              return SizedBox(
                width: 82,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CategoryProductsPage(category: category),
                      ),
                    );
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primaryPurple.withValues(alpha: 0.08),
                          border: Border.all(
                            color: AppTheme.borderSubtle,
                            width: 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: category.imageUrl.isEmpty
                            ? const Icon(
                                Icons.category_outlined,
                                color: AppTheme.primaryPurple,
                                size: 30,
                              )
                            : category.isNetworkImage
                            ? Image.network(
                                category.imageUrl,
                                fit: BoxFit.cover,
                                loadingBuilder: (_, child, progress) =>
                                    progress == null
                                    ? child
                                    : const ShimmerBox(shape: BoxShape.circle),
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.category_outlined,
                                  color: AppTheme.primaryPurple,
                                  size: 30,
                                ),
                              )
                            : Image.asset(category.imageUrl, fit: BoxFit.cover),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
