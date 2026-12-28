import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/features/auth/presentation/pages/auth_page.dart';
import 'package:trustcart/features/auth/presentation/providers/auth_provider.dart';
import 'package:trustcart/features/auth/presentation/widgets/profile_avatar_widget.dart';
import 'package:trustcart/features/orders/presentation/pages/orders_page.dart';
import 'package:trustcart/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:trustcart/features/profile/presentation/widgets/contact_us_sheet.dart';
import 'package:trustcart/features/profile/presentation/widgets/interactive_footer_artwork.dart';
import 'package:trustcart/features/wishlist/presentation/pages/wishlist_page.dart';
import 'package:trustcart/features/wishlist/presentation/providers/wishlist_provider.dart';

/// User profile and account overview page.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  void _openAuth(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const PhoneAuthPage()));
  }

  void _openEditProfile(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const EditProfilePage()));
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true) {
      await ref.read(authProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final profile = authState.profile;
    final wishlistCount = ref.watch(wishlistProvider.select((s) => s.length));

    final rawName = profile?.displayName ?? user?.displayName ?? '';
    final displayName = rawName.trim().isNotEmpty
        ? rawName.trim()
        : 'TrustCart Member';
    final contactSubtitle = (user?.phoneNumber?.isNotEmpty ?? false)
        ? user!.phoneNumber!
        : (user?.email?.isNotEmpty ?? false)
        ? user!.email!
        : 'Verified account';
    final gender = profile?.gender;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.tablet),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: authState.isSignedIn
                      ? () => _openEditProfile(context)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            ProfileAvatarWidget(
                              radius: 32,
                              photoPath: profile?.photoPath,
                              photoUrl: user?.photoURL ?? profile?.photoUrl,
                              displayName: authState.isSignedIn
                                  ? displayName
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          authState.isSignedIn
                                              ? displayName
                                              : 'TrustCart Guest',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      if (authState.isSignedIn) ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.verified_rounded,
                                          size: 18,
                                          color: Colors.green,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    authState.isSignedIn ? contactSubtitle : 'Login or sign up to sync your account',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  if (authState.isSignedIn &&
                                      gender != null) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryPurple
                                            .withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        gender.label,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primaryPurple,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (!authState.isSignedIn) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 48,
                            child: FilledButton.icon(
                              onPressed: () => _openAuth(context),
                              icon: const Icon(Icons.login_rounded, size: 19),
                              label: const Text(
                                'Login / Sign Up',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.favorite_border_rounded),
                      title: const Text('My Wishlist'),
                      trailing: wishlistCount > 0
                          ? Text(
                              '$wishlistCount items',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const WishlistPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.local_shipping_outlined),
                      title: const Text('Orders & Tracking'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const OrdersPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.location_on_outlined),
                      title: Text('Saved Addresses'),
                      trailing: Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.support_agent_rounded),
                      title: const Text('Contact Us'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showContactUsSheet(context),
                    ),
                    if (authState.isSignedIn) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.logout_rounded,
                          color: Colors.red,
                        ),
                        title: const Text(
                          'Sign Out',
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () => _confirmSignOut(context, ref),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  '${ApiConstants.appName} • v1.0.0',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const InteractiveFooterArtwork(),
              if (ResponsiveLayout.isMobile(context)) ...[
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    '© ${DateTime.now().year} ${ApiConstants.appName}. All rights reserved.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade500,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
