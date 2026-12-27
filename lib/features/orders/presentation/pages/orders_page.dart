import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/theme/app_theme.dart';

/// Displays the user's orders list (currently always empty).
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders & Tracking'),
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryPurple,
        backgroundColor: Colors.white,
        onRefresh: _onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RepaintBoundary(
                        child: Image.asset(
                          'assets/images/empty_orders.webp',
                          height: 260,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .moveY(
                              begin: 0,
                              end: -8,
                              duration: 1400.ms,
                              curve: Curves.easeInOutSine,
                            ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'No orders yet',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Text(
                          'Looks like you haven’t placed any orders yet. '
                          'Start shopping to see your orders here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
