import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/navigation/presentation/providers/navigation_provider.dart';
import 'package:trustcart/features/wishlist/presentation/pages/wishlist_page.dart';
import 'package:trustcart/features/wishlist/presentation/providers/wishlist_provider.dart';

/// User profile and account overview page.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cartCount = ref.watch(cartProvider.select((s) => s.totalItems));
    final wishlistCount = ref.watch(wishlistProvider.select((s) => s.length));

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: Breakpoints.tablet,
          ),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor:
                            colorScheme.primary.withValues(alpha: 0.12),
                        child: Icon(
                          Icons.person_rounded,
                          size: 32,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TrustCart Guest',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sign in to sync orders and wishlist',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.shopping_cart_outlined),
                      title: const Text('My Cart'),
                      trailing: Text(
                        '$cartCount items',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () => ref
                          .read(selectedTabProvider.notifier)
                          .select(AppTab.cart),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.favorite_border_rounded),
                      title: const Text('My Wishlist'),
                      trailing: Text(
                        '$wishlistCount items',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const WishlistPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.local_shipping_outlined),
                      title: Text('Orders & Tracking'),
                      trailing: Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.location_on_outlined),
                      title: Text('Saved Addresses'),
                      trailing: Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.help_outline_rounded),
                      title: Text('Help & Support'),
                      trailing: Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  '${ApiConstants.appName} • v1.0.0',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
