import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trustcart/core/network/api_client.dart';
import 'package:trustcart/features/cart/presentation/providers/cart_provider.dart';
import 'package:trustcart/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:trustcart/features/catalog/presentation/widgets/promo_banner_carousel.dart';
import 'package:trustcart/main.dart';

class _FakeApiClient implements ApiClient {
  @override
  Future<Map<String, dynamic>> get(String endpoint) async {
    return {
      'banners': [
        {
          'id': 'b1',
          'imageUrl': 'assets/images/banners/christmas_santa.webp',
          'categoryId': 'all',
        },
        {
          'id': 'b2',
          'imageUrl': 'assets/images/banners/shoes.webp',
          'categoryId': 'fashion',
        },
      ],
      'categories': [
        {'id': 'all', 'name': 'All', 'icon': 'apps'},
        {'id': 'electronics', 'name': 'Electronics', 'icon': 'devices'},
        {'id': 'fashion', 'name': 'Fashion', 'icon': 'checkroom'},
      ],
      'products': [
        {
          'id': 'p1',
          'title': 'Studio Headphones',
          'description': 'Wireless audio.',
          'price': 1299.0,
          'originalPrice': 1599.0,
          'rating': 4.8,
          'reviewCount': 50,
          'categoryId': 'electronics',
          'imageUrl': '',
          'inStock': true,
          'badge': 'Best Seller',
        },
        {
          'id': 'p2',
          'title': 'Cotton Hoodie',
          'description': 'Soft fleece.',
          'price': 699.0,
          'originalPrice': null,
          'rating': 4.5,
          'reviewCount': 20,
          'categoryId': 'fashion',
          'imageUrl': '',
          'inStock': true,
          'badge': null,
        },
      ],
    };
  }
}

void main() {
  testWidgets('TrustCart loads catalog, filters categories, and adds to cart',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(_FakeApiClient()),
        ],
        child: const TrustCartApp(),
      ),
    );

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }

    await settle();

    expect(find.text('TrustCart'), findsOneWidget);
    expect(find.byType(PromoBannerCarousel), findsOneWidget);
    expect(find.text('Studio Headphones'), findsOneWidget);
    expect(find.text('Cotton Hoodie'), findsOneWidget);

    // Verify carousel auto-slides cleanly
    await tester.pump(const Duration(seconds: 4));
    await settle();
    expect(find.byType(PromoBannerCarousel), findsOneWidget);

    // Filter by Electronics
    await tester.tap(find.widgetWithText(FilterChip, 'Electronics'));
    await settle();

    expect(find.text('Studio Headphones'), findsOneWidget);
    expect(find.text('Cotton Hoodie'), findsNothing);

    // Open product detail and add to cart
    await tester.ensureVisible(find.text('Studio Headphones'));
    await settle();
    await tester.tap(find.text('Studio Headphones'));
    await settle();

    final addToCartButton =
        find.byIcon(Icons.add_shopping_cart_rounded).first;
    await tester.tap(addToCartButton);
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(TrustCartApp)),
    );
    expect(container.read(cartProvider).totalItems, 1);
    expect(container.read(cartProvider).subtotal, 1299.0);
    expect(container.read(cartProvider).shippingFee, 0.0);

    // Return to home
    await tester.pageBack();
    await settle();

    // Switch to Category, Cart, and Profile tabs
    await tester.tap(find.text('Category'));
    await settle();
    expect(find.text('Categories'), findsOneWidget);

    await tester.tap(find.text('Cart'));
    await settle();
    expect(find.text('Your Cart'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await settle();
    expect(find.text('TrustCart Guest'), findsOneWidget);
    expect(find.text('My Wishlist'), findsOneWidget);

    await tester.tap(find.text('My Wishlist'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your wishlist is empty'), findsOneWidget);
  });
}
