import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../services/shared_pref_service.dart';
import 'cart_state.dart';

class CartNotifier extends StateNotifier<CartState> {
  final SharedPrefService sharedPrefService;

  CartNotifier({required this.sharedPrefService}) : super(const CartState());

  Future<void> loadCart() async {
    state = state.copyWith(isLoading: true);
    final cartItems = await sharedPrefService.getCartProducts();
    state = state.copyWith(cartItems: cartItems, isLoading: false);
  }

  Future<void> addToCart(String productId, {int quantity = 1}) async {
    final newCartItems = Map<String, int>.from(state.cartItems);
    newCartItems[productId] = (newCartItems[productId] ?? 0) + quantity;
    state = state.copyWith(cartItems: newCartItems);
    await sharedPrefService.setCartProducts(newCartItems);
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final newCartItems = Map<String, int>.from(state.cartItems);
    if (quantity <= 0) {
      newCartItems.remove(productId);
    } else {
      newCartItems[productId] = quantity;
    }
    state = state.copyWith(cartItems: newCartItems);
    await sharedPrefService.setCartProducts(newCartItems);
  }

  Future<void> incrementQuantity(String productId) async {
    final currentQty = state.cartItems[productId] ?? 0;
    await updateQuantity(productId, currentQty + 1);
  }

  Future<void> decrementQuantity(String productId) async {
    final currentQty = state.cartItems[productId] ?? 0;
    if (currentQty > 0) {
      await updateQuantity(productId, currentQty - 1);
    }
  }

  Future<void> removeFromCart(String productId) async {
    final newCartItems = Map<String, int>.from(state.cartItems);
    newCartItems.remove(productId);
    state = state.copyWith(cartItems: newCartItems);
    await sharedPrefService.setCartProducts(newCartItems);
  }

  Future<void> clearCart() async {
    state = state.copyWith(cartItems: {});
    await sharedPrefService.clearCart();
  }

  int getQuantity(String productId) {
    return state.cartItems[productId] ?? 0;
  }
}
