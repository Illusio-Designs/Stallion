import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/order_model.dart';
import '../../data/repo/offer_repo.dart';
import '../../data/repo/order_repo.dart';
import 'cart_pricing_state.dart';

class CartPricingNotifier extends StateNotifier<CartPricingState> {
  final OfferRepo offerRepo;
  final OrderRepo orderRepo;

  Timer? _debounce;
  int _refreshGeneration = 0;
  List<OrderItemModel> _lastItems = const [];

  CartPricingNotifier({required this.offerRepo, required this.orderRepo})
    : super(const CartPricingState());

  /// Debounced refresh of available offers + quote for [items].
  void scheduleRefresh(List<OrderItemModel> items) {
    _lastItems = List<OrderItemModel>.from(items);
    _debounce?.cancel();
    if (items.isEmpty) {
      clear();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(refresh(items));
    });
  }

  Future<void> refresh(List<OrderItemModel> items) async {
    if (items.isEmpty) {
      clear();
      return;
    }

    final generation = ++_refreshGeneration;
    state = state.copyWith(isLoading: true, errorMessage: null);

    final offers = await offerRepo.getAvailableOffers(items);
    if (generation != _refreshGeneration) return;

    var selectedId = state.selectedOfferId;
    if (selectedId != null &&
        !offers.any((o) => o.offerId == selectedId)) {
      selectedId = null;
    }

    final quote = await orderRepo.quoteOrder(
      orderItems: items,
      offerId: selectedId,
    );
    if (generation != _refreshGeneration) return;

    state = state.copyWith(
      availableOffers: offers,
      selectedOfferId: selectedId,
      clearSelectedOffer: selectedId == null,
      quote: quote,
      clearQuote: quote == null,
      isLoading: false,
      errorMessage: quote == null && orderRepo.errorMessage.isNotEmpty
          ? orderRepo.errorMessage
          : (offers.isEmpty && offerRepo.errorMessage.isNotEmpty
                ? offerRepo.errorMessage
                : null),
    );
  }

  Future<void> selectOffer(String? offerId) async {
    final nextId = (offerId != null && offerId == state.selectedOfferId)
        ? null
        : offerId;

    state = state.copyWith(
      selectedOfferId: nextId,
      clearSelectedOffer: nextId == null,
      isLoading: true,
      errorMessage: null,
    );

    final items = _lastItems;
    if (items.isEmpty) {
      state = state.copyWith(isLoading: false, clearQuote: true);
      return;
    }

    final generation = ++_refreshGeneration;
    final quote = await orderRepo.quoteOrder(
      orderItems: items,
      offerId: nextId,
    );
    if (generation != _refreshGeneration) return;

    state = state.copyWith(
      quote: quote,
      clearQuote: quote == null,
      isLoading: false,
      errorMessage: quote == null && orderRepo.errorMessage.isNotEmpty
          ? orderRepo.errorMessage
          : null,
    );
  }

  void clear() {
    _debounce?.cancel();
    _refreshGeneration++;
    _lastItems = const [];
    state = const CartPricingState();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
