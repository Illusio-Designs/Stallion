import 'package:json_annotation/json_annotation.dart';

import '../../utils/parsers.dart';
import 'offer_model.dart';

part 'order_quote_model.g.dart';

@JsonSerializable(explicitToJson: true)
class OrderQuoteModel {
  @JsonKey(fromJson: doubleFromJson)
  final double subtotal;
  @JsonKey(name: 'discount_total', fromJson: doubleFromJson)
  final double discountTotal;
  @JsonKey(name: 'order_total', fromJson: doubleFromJson)
  final double orderTotal;
  @JsonKey(name: 'applied_offer')
  final AppliedOfferModel? appliedOffer;
  final List<OrderQuoteLineModel> lines;

  const OrderQuoteModel({
    required this.subtotal,
    required this.discountTotal,
    required this.orderTotal,
    this.appliedOffer,
    required this.lines,
  });

  factory OrderQuoteModel.fromJson(Map<String, dynamic> json) =>
      _$OrderQuoteModelFromJson(json);
  Map<String, dynamic> toJson() => _$OrderQuoteModelToJson(this);
}

@JsonSerializable()
class OrderQuoteLineModel {
  @JsonKey(name: 'product_id')
  final String productId;
  @JsonKey(fromJson: intFromJson)
  final int quantity;
  @JsonKey(fromJson: doubleFromJson)
  final double price;
  @JsonKey(fromJson: doubleFromJson)
  final double discount;
  @JsonKey(name: 'final_price', fromJson: doubleFromJson)
  final double finalPrice;

  const OrderQuoteLineModel({
    required this.productId,
    required this.quantity,
    required this.price,
    required this.discount,
    required this.finalPrice,
  });

  factory OrderQuoteLineModel.fromJson(Map<String, dynamic> json) =>
      _$OrderQuoteLineModelFromJson(json);
  Map<String, dynamic> toJson() => _$OrderQuoteLineModelToJson(this);
}
