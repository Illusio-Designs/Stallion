import 'package:equatable/equatable.dart';

import '../../data/models/order_model.dart';

class OrderState extends Equatable {
  final List<OrderModel> orders;
  final String? errorMessage;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;

  const OrderState({
    this.orders = const [],
    this.errorMessage,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = false,
  });

  OrderState copyWith({
    List<OrderModel>? orders,
    String? errorMessage,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  List<Object?> get props => [
    orders,
    errorMessage,
    isLoading,
    isLoadingMore,
    hasMore,
  ];
}
