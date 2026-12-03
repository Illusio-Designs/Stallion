import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/order_model.dart';
import '../../data/repo/order_repo.dart';
import 'order_state.dart';

class OrderNotifier extends StateNotifier<OrderState> {
  final OrderRepo orderRepo;

  OrderNotifier({required this.orderRepo}) : super(const OrderState());

  Future<void> loadOrders() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final orders = await orderRepo.getOrders();
    state = state.copyWith(
      orders: orders,
      errorMessage: orderRepo.errorMessage.isNotEmpty
          ? orderRepo.errorMessage
          : null,
      isLoading: false,
      hasMore: orderRepo.hasMore,
    );
  }

  Future<void> loadMoreOrders() async {
    if (state.isLoadingMore || !state.hasMore) return;
    final nextPage = (orderRepo.pagination?.page ?? 1) + 1;
    state = state.copyWith(isLoadingMore: true);
    final orders = await orderRepo.getOrders(page: nextPage, append: true);
    state = state.copyWith(
      orders: orders,
      errorMessage: orderRepo.errorMessage.isNotEmpty
          ? orderRepo.errorMessage
          : null,
      isLoadingMore: false,
      hasMore: orderRepo.hasMore,
    );
  }

  Future<bool> createOrder(
    OrderModel order,
    String zoneId, {
    String? offerId,
  }) async {
    state = state.copyWith(isLoading: true);
    final result = await orderRepo.createOrder(
      order: order,
      zoneId: zoneId,
      offerId: offerId,
    );
    if (result != null) {
      await loadOrders();
      return true;
    } else {
      state = state.copyWith(
        errorMessage: orderRepo.errorMessage,
        isLoading: false,
      );
      return false;
    }
  }
}
