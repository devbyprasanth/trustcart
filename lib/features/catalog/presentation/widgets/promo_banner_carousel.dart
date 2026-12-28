import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/utils/app_launcher.dart';
import 'package:trustcart/core/widgets/shimmer_box.dart';
import 'package:trustcart/features/catalog/domain/entities/banner_item.dart';
import 'package:trustcart/features/catalog/presentation/pages/category_products_page.dart';
import 'package:trustcart/features/catalog/presentation/pages/product_detail_page.dart';
import 'package:trustcart/features/catalog/presentation/providers/catalog_providers.dart';

/// Responsive infinite-looping banner carousel.
///
/// Full curved banner cards slide smoothly off the left edge while the next
/// curved card enters from the right edge. Because it loops infinitely via a
/// virtual page offset, both edges are always populated with zero empty gap on
/// initial load.
class PromoBannerCarousel extends ConsumerStatefulWidget {
  const PromoBannerCarousel({
    super.key,
    required this.banners,
    this.autoSlideInterval = const Duration(seconds: 4),
  });

  final List<BannerItem> banners;
  final Duration autoSlideInterval;

  @override
  ConsumerState<PromoBannerCarousel> createState() =>
      _PromoBannerCarouselState();
}

class _PromoBannerCarouselState extends ConsumerState<PromoBannerCarousel> {
  static const int _virtualLoopMultiplier = 1000;

  PageController? _pageController;
  Timer? _autoSlideTimer;
  int _currentIndex = 0;
  double _lastViewportFraction = 0;

  int _initialVirtualPage(int total) {
    if (total <= 1) return 0;
    return total * (_virtualLoopMultiplier ~/ 2) + _currentIndex;
  }

  void _ensureController(double viewportFraction) {
    final total = widget.banners.length;
    if (_pageController != null && _lastViewportFraction == viewportFraction) {
      return;
    }
    _currentIndex = total == 0 ? 0 : _currentIndex % total;
    _pageController?.dispose();
    _lastViewportFraction = viewportFraction;
    _pageController = PageController(
      initialPage: _initialVirtualPage(total),
      viewportFraction: viewportFraction,
    );
  }

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  @override
  void didUpdateWidget(covariant PromoBannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length != widget.banners.length) {
      _currentIndex = 0;
      _startAutoSlide();
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    final total = widget.banners.length;
    if (total <= 1) return;

    _autoSlideTimer = Timer.periodic(widget.autoSlideInterval, (_) {
      final controller = _pageController;
      if (!mounted || controller == null || !controller.hasClients) return;

      final currentPage = controller.page?.round() ?? controller.initialPage;
      controller.animateToPage(
        currentPage + 1,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _stepPage(int delta) {
    final controller = _pageController;
    final total = widget.banners.length;
    if (controller == null || !controller.hasClients || total <= 1) return;

    final currentPage = controller.page?.round() ?? controller.initialPage;
    controller.animateToPage(
      currentPage + delta,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
    _startAutoSlide();
  }

  void _goToBanner(int targetIndex) {
    final controller = _pageController;
    final total = widget.banners.length;
    if (controller == null || !controller.hasClients || total <= 1) return;

    final currentPage = controller.page?.round() ?? controller.initialPage;
    final currentMod = currentPage % total;
    var delta = targetIndex - currentMod;
    if (delta > total / 2) delta -= total;
    if (delta < -total / 2) delta += total;

    controller.animateToPage(
      currentPage + delta,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
    _startAutoSlide();
  }

  Future<void> _handleBannerTap(BannerItem banner) async {
    final value = banner.linkValue.trim();
    if (value.isEmpty) return;

    switch (banner.linkType) {
      case BannerLinkType.custom:
        final opened = await AppLauncher.openUrl(value);
        if (!opened && mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Unable to open link.'),
                duration: Duration(seconds: 2),
              ),
            );
        }
        return;

      case BannerLinkType.product:
        final catalog = ref.read(catalogProvider).asData?.value;
        if (catalog == null) return;
        final matches = catalog.products.where((p) => p.id == value);
        if (matches.isEmpty) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProductDetailPage(product: matches.first),
          ),
        );
        return;

      case BannerLinkType.category:
        if (value == 'all') {
          ref.read(selectedCategoryProvider.notifier).select('all');
          return;
        }
        final catalog = ref.read(catalogProvider).asData?.value;
        if (catalog == null) {
          ref.read(selectedCategoryProvider.notifier).select(value);
          return;
        }
        final matches = catalog.categories.where((c) => c.id == value);
        if (matches.isEmpty) {
          ref.read(selectedCategoryProvider.notifier).select(value);
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CategoryProductsPage(category: matches.first),
          ),
        );
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.banners.length;
    if (total == 0) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= Breakpoints.tablet;
        final isTablet =
            width >= Breakpoints.mobile && width < Breakpoints.tablet;

        // Infinite edge-to-edge carousel:
        // - Single banner: full width with comfortable side padding.
        // - Multiple banners: active curved card centered while previous and
        //   next curved cards peek symmetrically from the left & right edges.
        final viewportFraction = total <= 1
            ? 1.0
            : isDesktop
            ? 0.45
            : isTablet
            ? 0.68
            : 0.90;
        final cardPadding = isDesktop || isTablet ? 8.0 : 6.0;
        final cardWidth = (width * viewportFraction) - (cardPadding * 2);
        final height = (cardWidth / 2.2).clamp(
          isDesktop ? 190.0 : 148.0,
          isDesktop
              ? 280.0
              : isTablet
              ? 260.0
              : 220.0,
        );

        _ensureController(viewportFraction);
        final enableLoop = total > 1;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: enableLoop ? null : total,
                    onPageChanged: (virtualIndex) {
                      final index = virtualIndex % total;
                      if (index != _currentIndex) {
                        setState(() => _currentIndex = index);
                      }
                      _startAutoSlide();
                    },
                    itemBuilder: (context, virtualIndex) {
                      final banner = widget.banners[virtualIndex % total];
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: total <= 1
                              ? horizontalPaddingForWidth(width)
                              : cardPadding,
                        ),
                        child: _CurvedBannerCard(
                          banner: banner,
                          onTap: () => _handleBannerTap(banner),
                        ),
                      );
                    },
                  ),
                  if ((isTablet || isDesktop) && total > 1) ...[
                    Positioned(
                      left: 14,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _CarouselNavButton(
                          icon: Icons.chevron_left_rounded,
                          onPressed: () => _stepPage(-1),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _CarouselNavButton(
                          icon: Icons.chevron_right_rounded,
                          onPressed: () => _stepPage(1),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (total > 1) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(total, (index) {
                  final isActive = index == _currentIndex;
                  return GestureDetector(
                    onTap: () => _goToBanner(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: isActive ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CurvedBannerCard extends StatelessWidget {
  const _CurvedBannerCard({required this.banner, required this.onTap});

  final BannerItem banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: banner.imageUrl.isEmpty
            ? Container(
                color: Theme.of(context).colorScheme.primary,
                child: const Center(
                  child: Icon(
                    Icons.local_offer_outlined,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              )
            : banner.isNetworkImage
            ? Image.network(
                banner.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                loadingBuilder: (_, child, progress) {
                  if (progress == null) return child;
                  return ShimmerBox(borderRadius: BorderRadius.circular(20));
                },
                errorBuilder: (_, _, _) => Container(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.1),
                ),
              )
            : Image.asset(
                banner.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
      ),
    );
  }
}

class _CarouselNavButton extends StatelessWidget {
  const _CarouselNavButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.42),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        iconSize: 22,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
