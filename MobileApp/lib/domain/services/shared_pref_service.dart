import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../config/shared_pref_keys.dart';

class SharedPrefService {
  Future<String> getAccessToken() async {
    final instance = await SharedPreferences.getInstance();
    return instance.getString(SharedPrefKeys.accessToken) ?? '';
  }

  Future<void> setAccessToken(String accessToken) async {
    final instance = await SharedPreferences.getInstance();
    await instance.setString(SharedPrefKeys.accessToken, accessToken);
  }

  Future<void> removeAccessToken() async {
    final instance = await SharedPreferences.getInstance();
    await instance.remove(SharedPrefKeys.accessToken);
  }

  Future<String> getRole() async {
    final instance = await SharedPreferences.getInstance();
    return instance.getString(SharedPrefKeys.role) ?? '';
  }

  Future<void> setRole(String role) async {
    final instance = await SharedPreferences.getInstance();
    await instance.setString(SharedPrefKeys.role, role);
  }

  Future<void> removeRole() async {
    final instance = await SharedPreferences.getInstance();
    await instance.remove(SharedPrefKeys.role);
  }

  // Cart Products - Map<String, int> where key is productId and value is count
  Future<Map<String, int>> getCartProducts() async {
    final instance = await SharedPreferences.getInstance();
    final jsonString = instance.getString(SharedPrefKeys.cartProducts);
    if (jsonString == null || jsonString.isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as int));
    } catch (e) {
      return {};
    }
  }

  Future<void> setCartProducts(Map<String, int> cartProducts) async {
    final instance = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(cartProducts);
    await instance.setString(SharedPrefKeys.cartProducts, jsonString);
  }

  Future<void> addToCart(String productId, int quantity) async {
    final cart = await getCartProducts();
    cart[productId] = (cart[productId] ?? 0) + quantity;
    await setCartProducts(cart);
  }

  Future<void> updateCartItem(String productId, int quantity) async {
    final cart = await getCartProducts();
    if (quantity <= 0) {
      cart.remove(productId);
    } else {
      cart[productId] = quantity;
    }
    await setCartProducts(cart);
  }

  Future<void> removeFromCart(String productId) async {
    final cart = await getCartProducts();
    cart.remove(productId);
    await setCartProducts(cart);
  }

  Future<int> getCartItemCount(String productId) async {
    final cart = await getCartProducts();
    return cart[productId] ?? 0;
  }

  Future<void> clearCart() async {
    final instance = await SharedPreferences.getInstance();
    await instance.remove(SharedPrefKeys.cartProducts);
  }

  Future<void> clearAll() async {
    final instance = await SharedPreferences.getInstance();
    await instance.clear();
  }
}
