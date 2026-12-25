import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';

/// Manages the user's wishlisted products independently of the cart.
class WishlistNotifier extends Notifier<List<Product>> {
  @override
  List<Product> build() => const [];

  bool isWishlisted(String productId) =>
      state.any((product) => product.id == productId);

  /// Toggles [product] in the wishlist and returns `true` if added.
  bool toggle(Product product) {
    if (isWishlisted(product.id)) {
      remove(product.id);
      return false;
    }
    state = [...state, product];
    return true;
  }

  void remove(String productId) {
    state = state.where((product) => product.id != productId).toList();
  }

  void clear() {
    state = const [];
  }
}

final wishlistProvider = NotifierProvider<WishlistNotifier, List<Product>>(
  WishlistNotifier.new,
);
