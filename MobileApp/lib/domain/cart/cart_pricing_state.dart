import 'package:equatable/equatable.dart';

import '../../data/models/offer_model.dart';
import '../../data/models/order_quote_model.dart';

class CartPricingState extends Equatable {
  final List<OfferModel> availableOffers;
  final String? selectedOfferId;
  final OrderQuoteModel? quote;
  final bool isLoading;
  final String? errorMessage;

  const CartPricingState({
    this.availableOffers = const [],
    this.selectedOfferId,
    this.quote,
    this.isLoading = false,
    this.errorMessage,
  });

  CartPricingState copyWith({
    List<OfferModel>? availableOffers,
    String? selectedOfferId,
    OrderQuoteModel? quote,
    bool? isLoading,
    String? errorMessage,
    bool clearSelectedOffer = false,
    bool clearQuote = false,
  }) {
    return CartPricingState(
      availableOffers: availableOffers ?? this.availableOffers,
      selectedOfferId: clearSelectedOffer
          ? null
          : (selectedOfferId ?? this.selectedOfferId),
      quote: clearQuote ? null : (quote ?? this.quote),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    availableOffers,
    selectedOfferId,
    quote,
    isLoading,
    errorMessage,
  ];
}
