// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_quote_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderQuoteModel _$OrderQuoteModelFromJson(Map<String, dynamic> json) =>
    OrderQuoteModel(
      subtotal: doubleFromJson(json['subtotal']),
      discountTotal: doubleFromJson(json['discount_total']),
      orderTotal: doubleFromJson(json['order_total']),
      appliedOffer: json['applied_offer'] == null
          ? null
          : AppliedOfferModel.fromJson(
              json['applied_offer'] as Map<String, dynamic>,
            ),
      lines: (json['lines'] as List<dynamic>)
          .map((e) => OrderQuoteLineModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$OrderQuoteModelToJson(OrderQuoteModel instance) =>
    <String, dynamic>{
      'subtotal': instance.subtotal,
      'discount_total': instance.discountTotal,
      'order_total': instance.orderTotal,
      'applied_offer': instance.appliedOffer?.toJson(),
      'lines': instance.lines.map((e) => e.toJson()).toList(),
    };

OrderQuoteLineModel _$OrderQuoteLineModelFromJson(Map<String, dynamic> json) =>
    OrderQuoteLineModel(
      productId: json['product_id'] as String,
      quantity: intFromJson(json['quantity']),
      price: doubleFromJson(json['price']),
      discount: doubleFromJson(json['discount']),
      finalPrice: doubleFromJson(json['final_price']),
    );

Map<String, dynamic> _$OrderQuoteLineModelToJson(
  OrderQuoteLineModel instance,
) => <String, dynamic>{
  'product_id': instance.productId,
  'quantity': instance.quantity,
  'price': instance.price,
  'discount': instance.discount,
  'final_price': instance.finalPrice,
};
