import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/order_repo.dart';
import '../../utils/get_it_instance.dart';
import 'order_notifier.dart';
import 'order_state.dart';

final orderProvider = StateNotifierProvider<OrderNotifier, OrderState>((ref) {
  final orderRepo = getIt.get<OrderRepo>();
  return OrderNotifier(orderRepo: orderRepo);
});
