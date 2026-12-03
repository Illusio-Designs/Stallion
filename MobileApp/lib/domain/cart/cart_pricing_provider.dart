import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/offer_repo.dart';
import '../../data/repo/order_repo.dart';
import '../../utils/get_it_instance.dart';
import 'cart_pricing_notifier.dart';
import 'cart_pricing_state.dart';

final cartPricingProvider =
    StateNotifierProvider<CartPricingNotifier, CartPricingState>((ref) {
      return CartPricingNotifier(
        offerRepo: getIt.get<OfferRepo>(),
        orderRepo: getIt.get<OrderRepo>(),
      );
    });
