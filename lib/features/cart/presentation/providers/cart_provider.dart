import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/features/cart/domain/entities/cart_item.dart';
import 'package:trustcart/features/catalog/domain/entities/product.dart';

/// Immutable state for the shopping cart.
@immutable
class CartState {
  const CartState({this.items = const []});

  final List<CartItem> items;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.lineTotal);

  /// Free shipping on orders >= ₹999, otherwise ₹49 flat rate.
  double get shippingFee => subtotal == 0 || subtotal >= 999 ? 0.0 : 49.0;

  double get total => subtotal + shippingFee;

  bool containsProduct(String productId) =>
      items.any((item) => item.product.id == productId);

  CartState copyWith({List<CartItem>? items}) {
    return CartState(items: List.unmodifiable(items ?? this.items));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartState &&
          runtimeType == other.runtimeType &&
          listEquals(items, other.items);

  @override
  int get hashCode => Object.hashAll(items);
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  void addToCart(Product product, {int quantity = 1}) {
    final existingIndex = state.items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex == -1) {
      state = state.copyWith(
        items: [
          ...state.items,
          CartItem(product: product, quantity: quantity),
        ],
      );
      return;
    }

    final updated = [...state.items];
    final current = updated[existingIndex];
    updated[existingIndex] = current.copyWith(
      quantity: current.quantity + quantity,
    );
    state = state.copyWith(items: updated);
  }

  void updateQuantity(String productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(productId);
      return;
    }

    final updated = state.items.map((item) {
      if (item.product.id == productId) {
        return item.copyWith(quantity: newQuantity);
      }
      return item;
    }).toList();

    state = state.copyWith(items: updated);
  }

  void removeFromCart(String productId) {
    state = state.copyWith(
      items: state.items.where((item) => item.product.id != productId).toList(),
    );
  }

  void clearCart() {
    state = const CartState();
  }
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);
