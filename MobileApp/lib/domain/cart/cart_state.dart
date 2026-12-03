import 'package:equatable/equatable.dart';

class CartState extends Equatable {
  final Map<String, int> cartItems; // productId -> quantity
  final bool isLoading;

  const CartState({
    this.cartItems = const {},
    this.isLoading = false,
  });

  int get totalItems => cartItems.values.fold(0, (sum, qty) => sum + qty);

  int getQuantity(String productId) => cartItems[productId] ?? 0;

  bool hasProduct(String productId) => cartItems.containsKey(productId);

  CartState copyWith({
    Map<String, int>? cartItems,
    bool? isLoading,
  }) {
    return CartState(
      cartItems: cartItems ?? this.cartItems,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [cartItems, isLoading];
}
