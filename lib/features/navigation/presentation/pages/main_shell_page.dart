import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/features/cart/presentation/pages/cart_page.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/catalog/presentation/pages/categories_page.dart';
import 'package:trustcart/features/catalog/presentation/pages/home_page.dart';
import 'package:trustcart/features/navigation/presentation/providers/navigation_provider.dart';
import 'package:trustcart/features/profile/presentation/pages/profile_page.dart';

/// Root responsive navigation shell with Home, Category, Cart, and Profile tabs.
class MainShellPage extends ConsumerStatefulWidget {
  const MainShellPage({super.key});

  @override
  ConsumerState<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends ConsumerState<MainShellPage> {
  static const Duration _exitWindow = Duration(seconds: 2);
  static const List<Widget> _pages = [
    HomePage(),
    CategoriesPage(),
    CartPage(isTab: true),
    ProfilePage(),
  ];

  DateTime? _lastBackPressAt;

  void _handleBackPressed(BuildContext context, int selectedIndex) {
    if (selectedIndex != AppTab.home) {
      _lastBackPressAt = null;
      ref.read(selectedTabProvider.notifier).select(AppTab.home);
      return;
    }

    final now = DateTime.now();
    final messenger = ScaffoldMessenger.of(context);

    if (_lastBackPressAt == null ||
        now.difference(_lastBackPressAt!) > _exitWindow) {
      _lastBackPressAt = now;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(
                    'assets/images/logo.webp',
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 10),
                const Flexible(child: Text('Press back again to exit')),
              ],
            ),
            duration: _exitWindow,
          ),
        );
      return;
    }

    messenger.hideCurrentSnackBar();
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(selectedTabProvider);
    final cartCount = ref.watch(cartProvider.select((s) => s.totalItems));
    final isWide = !ResponsiveLayout.isMobile(context);

    final body = IndexedStack(index: selectedIndex, children: _pages);

    final Widget scaffold;
    if (isWide) {
      scaffold = Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) =>
                  ref.read(selectedTabProvider.notifier).select(index),
              labelType: NavigationRailLabelType.all,
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: Text('Category'),
                ),
                NavigationRailDestination(
                  icon: Badge.count(
                    count: cartCount,
                    isLabelVisible: cartCount > 0,
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                  selectedIcon: Badge.count(
                    count: cartCount,
                    isLabelVisible: cartCount > 0,
                    child: const Icon(Icons.shopping_cart_rounded),
                  ),
                  label: const Text('Cart'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: body),
          ],
        ),
      );
    } else {
      scaffold = Scaffold(
        body: body,
        bottomNavigationBar: _TrustCartBottomNav(
          selectedIndex: selectedIndex,
          cartCount: cartCount,
          onSelect: (index) {
            if (index != selectedIndex) {
              HapticFeedback.selectionClick();
              ref.read(selectedTabProvider.notifier).select(index);
            }
          },
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackPressed(context, selectedIndex);
      },
      child: scaffold,
    );
  }
}

class _TrustCartBottomNav extends StatelessWidget {
  const _TrustCartBottomNav({
    required this.selectedIndex,
    required this.cartCount,
    required this.onSelect,
  });

  final int selectedIndex;
  final int cartCount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        badgeCount: 0,
      ),
      (
        label: 'Category',
        icon: Icons.grid_view_outlined,
        activeIcon: Icons.grid_view_rounded,
        badgeCount: 0,
      ),
      (
        label: 'Cart',
        icon: Icons.shopping_cart_outlined,
        activeIcon: Icons.shopping_cart_rounded,
        badgeCount: cartCount,
      ),
      (
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        badgeCount: 0,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: const Border(
          top: BorderSide(color: AppTheme.borderSubtle, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = index == selectedIndex;

                return Expanded(
                  child: _BottomNavItem(
                    label: item.label,
                    icon: item.icon,
                    activeIcon: item.activeIcon,
                    badgeCount: item.badgeCount,
                    isSelected: isSelected,
                    onTap: () => onSelect(index),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.badgeCount,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    final iconWidget = Icon(
      isSelected ? activeIcon : icon,
      size: 23,
      color: isSelected ? AppTheme.primaryPurple : AppTheme.textMuted,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: radius,
          splashColor: AppTheme.primaryPurple.withValues(alpha: 0.14),
          highlightColor: AppTheme.primaryPurple.withValues(alpha: 0.06),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryPurple.withValues(alpha: 0.10)
                  : Colors.transparent,
              borderRadius: radius,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: badgeCount > 0
                      ? Badge.count(
                          count: badgeCount,
                          isLabelVisible: true,
                          child: iconWidget,
                        )
                      : iconWidget,
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppTheme.primaryPurple
                        : AppTheme.textMuted,
                    letterSpacing: 0.1,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
