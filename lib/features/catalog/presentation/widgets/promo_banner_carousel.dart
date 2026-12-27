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

/// Auto-sliding full-image carousel where each curved banner card slides
/// from left/right into the center with adjacent cards peeking on the sides.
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
  PageController? _pageController;
  Timer? _autoSlideTimer;
  int _currentPage = 0;
  double _lastViewportFraction = 0;

  void _ensureController(double viewportFraction) {
    if (_pageController != null && _lastViewportFraction == viewportFraction) {
      return;
    }
    _pageController?.dispose();
    _lastViewportFraction = viewportFraction;
    _pageController = PageController(
      initialPage: _currentPage,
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
      _currentPage = 0;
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
    if (widget.banners.length <= 1) return;

    _autoSlideTimer = Timer.periodic(widget.autoSlideInterval, (_) {
      final controller = _pageController;
      if (!mounted || controller == null || !controller.hasClients) return;
      final nextPage = (_currentPage + 1) % widget.banners.length;
      controller.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _goToPage(int index) {
    final controller = _pageController;
    if (controller == null || !controller.hasClients) return;
    controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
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
    if (widget.banners.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= Breakpoints.tablet;
        final isTablet =
            width >= Breakpoints.mobile && width < Breakpoints.tablet;

        // Show 1 card + peek on mobile, ~1.5 on tablet, ~2 cards on desktop
        // so each banner keeps its exact 2.2:1 aspect ratio at any screen size.
        final viewportFraction = isDesktop
            ? 0.46
            : isTablet
            ? 0.62
            : 0.90;
        final cardWidth = (width * viewportFraction) - 12;
        final height = (cardWidth / 2.2).clamp(130.0, 290.0);
        _ensureController(viewportFraction);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.banners.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                      _startAutoSlide();
                    },
                    itemBuilder: (context, index) {
                      final banner = widget.banners[index];
                      return _CurvedBannerCard(
                        banner: banner,
                        onTap: () => _handleBannerTap(banner),
                      );
                    },
                  ),
                  if ((isTablet || isDesktop) && widget.banners.length > 1) ...[
                    Positioned(
                      left: 16,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _CarouselNavButton(
                          icon: Icons.chevron_left_rounded,
                          onPressed: () {
                            final prev =
                                (_currentPage - 1 + widget.banners.length) %
                                widget.banners.length;
                            _goToPage(prev);
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      right: 16,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _CarouselNavButton(
                          icon: Icons.chevron_right_rounded,
                          onPressed: () {
                            final next =
                                (_currentPage + 1) % widget.banners.length;
                            _goToPage(next);
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.banners.length > 1) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.banners.length, (index) {
                  final isActive = index == _currentPage;
                  return GestureDetector(
                    onTap: () => _goToPage(index),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Material(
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
      color: Colors.black.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        iconSize: 22,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
