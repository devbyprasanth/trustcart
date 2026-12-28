import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/theme/app_theme.dart';

class _FooterHotspot {
  const _FooterHotspot({
    required this.id,
    required this.title,
    required this.message,
    required this.icon,
    required this.accentColor,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final String id;
  final String title;
  final String message;
  final IconData icon;
  final Color accentColor;

  /// Normalized fractions (0.0 to 1.0) of the illustration dimensions.
  final double left;
  final double top;
  final double width;
  final double height;
}

/// Interactive vertical delivery illustration with accurate percentage-based
/// tap zones for each object (factory, truck, forklift, drone, scooter, van,
/// gift, homes, and delivery partner).
class InteractiveFooterArtwork extends StatefulWidget {
  const InteractiveFooterArtwork({super.key});

  /// Exact natural aspect ratio of `assets/images/profile_footer.webp` (686×1266).
  static const double _imageAspectRatio = 686 / 1266;

  /// Ordered back-to-front so smaller objects inside larger zones win taps.
  static const List<_FooterHotspot> _hotspots = [
    _FooterHotspot(
      id: 'factory',
      title: 'TrustCart Fulfillment Hub',
      message: 'Every order is quality-checked and packed with care.',
      icon: Icons.factory_outlined,
      accentColor: Color(0xFF2563EB),
      left: 0.04,
      top: 0.01,
      width: 0.82,
      height: 0.27,
    ),
    _FooterHotspot(
      id: 'truck',
      title: 'Dispatch Truck',
      message: 'Fresh shipments leave our warehouse every hour.',
      icon: Icons.local_shipping_outlined,
      accentColor: Color(0xFFEA580C),
      left: 0.65,
      top: 0.12,
      width: 0.19,
      height: 0.10,
    ),
    _FooterHotspot(
      id: 'forklift',
      title: 'Smart Warehouse',
      message: 'Fast pallet sorting keeps your orders moving quickly.',
      icon: Icons.inventory_2_outlined,
      accentColor: Color(0xFFD97706),
      left: 0.21,
      top: 0.25,
      width: 0.16,
      height: 0.08,
    ),
    _FooterHotspot(
      id: 'drone',
      title: 'Express Drone',
      message: 'Future air-drop delivery — always innovating for speed!',
      icon: Icons.flight_takeoff_rounded,
      accentColor: Color(0xFF0284C7),
      left: 0.15,
      top: 0.37,
      width: 0.18,
      height: 0.10,
    ),
    _FooterHotspot(
      id: 'gift',
      title: 'Gift Surprise',
      message: 'Festive deals & special offers packed right into your orders.',
      icon: Icons.card_giftcard_rounded,
      accentColor: Color(0xFFE11D48),
      left: 0.07,
      top: 0.50,
      width: 0.13,
      height: 0.08,
    ),
    _FooterHotspot(
      id: 'scooter',
      title: 'Express Bike Rider',
      message: 'Zipping through traffic for speedy doorstep delivery!',
      icon: Icons.two_wheeler_rounded,
      accentColor: Color(0xFFEA580C),
      left: 0.56,
      top: 0.39,
      width: 0.20,
      height: 0.12,
    ),
    _FooterHotspot(
      id: 'van',
      title: 'Delivery Van',
      message: 'Safe and insured transit across neighborhoods daily.',
      icon: Icons.airport_shuttle_outlined,
      accentColor: Color(0xFFD97706),
      left: 0.18,
      top: 0.54,
      width: 0.23,
      height: 0.12,
    ),
    _FooterHotspot(
      id: 'homes',
      title: 'Your Doorstep',
      message: 'Delivered right to your home, safe and on time.',
      icon: Icons.home_rounded,
      accentColor: Color(0xFF059669),
      left: 0.28,
      top: 0.65,
      width: 0.69,
      height: 0.24,
    ),
    _FooterHotspot(
      id: 'partner',
      title: 'Delivery Partner',
      message: 'Verified TrustCart partner bringing your parcel with a smile.',
      icon: Icons.person_pin_circle_outlined,
      accentColor: AppTheme.primaryPurple,
      left: 0.48,
      top: 0.81,
      width: 0.14,
      height: 0.13,
    ),
  ];

  @override
  State<InteractiveFooterArtwork> createState() =>
      _InteractiveFooterArtworkState();
}

class _InteractiveFooterArtworkState extends State<InteractiveFooterArtwork>
    with SingleTickerProviderStateMixin {
  _FooterHotspot? _activeHotspot;
  Timer? _hideTimer;

  late final AnimationController _glowController;
  Offset? _glowCenter;
  Color _glowColor = AppTheme.primaryPurple;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _glowController.dispose();
    super.dispose();
  }

  void _onTapHotspot(_FooterHotspot hotspot) {
    HapticFeedback.lightImpact();
    _hideTimer?.cancel();
    setState(() => _activeHotspot = hotspot);
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _activeHotspot = null);
      }
    });
  }

  void _onLongPressHotspot(
    _FooterHotspot hotspot,
    double width,
    double height,
  ) {
    HapticFeedback.mediumImpact();
    _hideTimer?.cancel();
    setState(() {
      _activeHotspot = hotspot;
      _glowCenter = Offset(
        (hotspot.left + hotspot.width / 2) * width,
        (hotspot.top + hotspot.height / 2) * height,
      );
      _glowColor = hotspot.accentColor;
    });
    _glowController.forward(from: 0);
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _activeHotspot = null);
      }
    });
  }

  void _dismissPopup() {
    _hideTimer?.cancel();
    setState(() => _activeHotspot = null);
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeHotspot;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: InteractiveFooterArtwork._imageAspectRatio,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/profile_footer.webp',
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                  if (_glowCenter != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _glowController,
                          builder: (_, _) {
                            final t = Curves.easeOutCubic.transform(
                              _glowController.value,
                            );
                            if (t == 0 || t >= 1) {
                              return const SizedBox.shrink();
                            }
                            final radius = 26.0 + (78.0 * t);
                            final opacity = (1.0 - t) * 0.65;
                            return CustomPaint(
                              painter: _SoftGlowPainter(
                                center: _glowCenter!,
                                radius: radius,
                                color: _glowColor.withValues(alpha: opacity),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  for (final hotspot in InteractiveFooterArtwork._hotspots)
                    Positioned(
                      left: hotspot.left * w,
                      top: hotspot.top * h,
                      width: hotspot.width * w,
                      height: hotspot.height * h,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _onTapHotspot(hotspot),
                        onLongPress: () => _onLongPressHotspot(hotspot, w, h),
                      ),
                    ),
                  if (active != null)
                    Positioned(
                      left: (active.left + active.width / 2) * w - 24,
                      top: (active.top + active.height / 2) * h - 24,
                      child: IgnorePointer(
                        child: _ActiveBeacon(
                          key: ValueKey(active.id),
                          color: active.accentColor,
                        ),
                      ),
                    ),
                  if (active != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      top: _popupTop(active, h),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 380),
                          child: _HotspotMessageCard(
                            hotspot: active,
                            onClose: _dismissPopup,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /// Places the message card cleanly just above/below the tapped object
  /// while staying inside the illustration bounds.
  double _popupTop(_FooterHotspot hotspot, double totalHeight) {
    final desired = (hotspot.top + hotspot.height) * totalHeight + 8;
    const estimatedCardHeight = 86.0;
    if (desired + estimatedCardHeight <= totalHeight - 8) {
      return desired;
    }
    final above = hotspot.top * totalHeight - estimatedCardHeight - 8;
    return above.clamp(8.0, totalHeight - estimatedCardHeight - 8);
  }
}

class _ActiveBeacon extends StatelessWidget {
  const _ActiveBeacon({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Expanding soft sonar ring
          Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.34),
                ),
              )
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(0.55, 0.55),
                end: const Offset(1.65, 1.65),
                duration: 1400.ms,
                curve: Curves.easeOutCubic,
              )
              .fadeOut(duration: 1400.ms, curve: Curves.easeOut),
          // Soft stationary glow halo
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.28),
            ),
          ),
          // Crisp tiny glowing core dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.65),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftGlowPainter extends CustomPainter {
  const _SoftGlowPainter({
    required this.center,
    required this.radius,
    required this.color,
  });

  final Offset center;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withValues(alpha: color.a * 0.45),
          color.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SoftGlowPainter oldDelegate) =>
      oldDelegate.center != center ||
      oldDelegate.radius != radius ||
      oldDelegate.color != color;
}

class _HotspotMessageCard extends StatelessWidget {
  const _HotspotMessageCard({required this.hotspot, required this.onClose});

  final _FooterHotspot hotspot;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hotspot.accentColor.withValues(alpha: 0.28),
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: hotspot.accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(hotspot.icon, color: hotspot.accentColor, size: 22),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotspot.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hotspot.message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textMuted,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: onClose,
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
