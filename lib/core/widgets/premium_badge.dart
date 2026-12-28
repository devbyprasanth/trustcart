import 'package:material_ui/material_ui.dart';

/// Sleek badge pill with a subtle diagonal light sheen sweeping left-to-right.
class PremiumBadge extends StatefulWidget {
  const PremiumBadge({
    super.key,
    required this.label,
    this.colors = const [Color(0xFF2B126E), Color(0xFF5B21B6)],
  });

  final String label;
  final List<Color> colors;

  @override
  State<PremiumBadge> createState() => _PremiumBadgeState();
}

class _PremiumBadgeState extends State<PremiumBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.colors,
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.26),
                  width: 0.8,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                  height: 1.1,
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) {
                    // Sweep smoothly across the badge during the first 55% of
                    // the cycle, then pause briefly for a calm, luxury feel.
                    final t = (_controller.value / 0.55).clamp(0.0, 1.0);
                    if (_controller.value > 0.55) {
                      return const SizedBox.shrink();
                    }
                    final x = -1.6 + (3.2 * Curves.easeInOut.transform(t));
                    return Align(
                      alignment: Alignment(x, 0),
                      child: Transform.rotate(
                        angle: 0.35,
                        child: Container(
                          width: 18,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.0),
                                Colors.white.withValues(alpha: 0.42),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
