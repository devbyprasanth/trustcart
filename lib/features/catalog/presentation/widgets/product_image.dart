import 'package:material_ui/material_ui.dart';

/// Displays a product image with loading and offline/error fallback states.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final BorderRadius borderRadius;
  final BoxFit fit;

  bool get _isNetworkImage =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        color: colorScheme.primary.withValues(alpha: 0.06),
        child: imageUrl.isEmpty
            ? _FallbackIcon(color: colorScheme.primary)
            : _isNetworkImage
                ? Image.network(
                    imageUrl,
                    fit: fit,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary.withValues(alpha: 0.5),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return _FallbackIcon(color: colorScheme.primary);
                    },
                  )
                : Image.asset(
                    imageUrl,
                    fit: fit,
                    errorBuilder: (context, error, stackTrace) {
                      return _FallbackIcon(color: colorScheme.primary);
                    },
                  ),
      ),
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.shopping_bag_outlined,
        size: 40,
        color: color.withValues(alpha: 0.45),
      ),
    );
  }
}
