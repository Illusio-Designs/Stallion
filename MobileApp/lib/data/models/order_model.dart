import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../utils/parsers.dart';
import 'offer_model.dart';

part 'order_model.g.dart';

List<OrderItemModel> _orderItemsFromJson(dynamic value) {
  List<dynamic> raw;
  if (value is String) {
    raw = jsonDecode(value) as List<dynamic>;
  } else if (value is List) {
    raw = value;
  } else {
    return [];
  }
  return raw
      .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
      .toList();
}

@JsonEnum()
enum OrderType {
  @JsonValue('party_order')
  partyOrder(value: 'party_order', name: 'Party Order'),
  @JsonValue('distributor_order')
  distributorOrder(value: 'distributor_order', name: 'Distributor Order'),
  @JsonValue('event_order')
  eventOrder(value: 'event_order', name: 'Event Order'),
  @JsonValue('visit_order')
  visitOrder(value: 'visit_order', name: 'Visit Order'),
  @JsonValue('whatsapp_order')
  whatsappOrder(value: 'whatsapp_order', name: 'Whatsapp Order');

  const OrderType({required this.value, required this.name});
  final String value;
  final String name;
}

@JsonEnum()
enum OrderStatus {
  @JsonValue('pending')
  pending(value: 'pending'),
  @JsonValue('processed')
  processed(value: 'processed'),
  @JsonValue('cancelled')
  cancelled(value: 'cancelled'),
  @JsonValue('dispatched')
  dispatched(value: 'dispatched'),
  @JsonValue('partially_dispatched')
  partiallyDispatched(value: 'partially_dispatched'),
  @JsonValue('hold_by_tray')
  holdByTray(value: 'hold_by_tray'),
  @JsonValue('completed')
  completed(value: 'completed');

  const OrderStatus({required this.value});
  final String value;
}

@JsonSerializable(explicitToJson: true)
class OrderModel extends Equatable {
  @JsonKey(name: 'order_id')
  final String orderId;
  @JsonKey(name: 'order_number')
  final String orderNumber;
  @JsonKey(name: 'order_date')
  final DateTime orderDate;
  @JsonKey(name: 'order_type')
  final OrderType orderType;
  @JsonKey(name: 'party_id')
  final String? partyId;
  @JsonKey(name: 'distributor_id')
  final String? distributorId;
  @JsonKey(name: 'salesman_id')
  final String? salesmanId;
  @JsonKey(name: 'event_id')
  final String? eventId;
  @JsonKey(name: 'order_status')
  final OrderStatus orderStatus;
  @JsonKey(name: 'order_total', fromJson: doubleFromJson)
  final double orderTotal;
  @JsonKey(fromJson: nullableDoubleFromJson)
  final double? subtotal;
  @JsonKey(name: 'discount_total', fromJson: nullableDoubleFromJson)
  final double? discountTotal;
  @JsonKey(name: 'applied_offer')
  final AppliedOfferModel? appliedOffer;
  @JsonKey(name: 'order_items', fromJson: _orderItemsFromJson)
  final List<OrderItemModel> orderItems;
  @JsonKey(name: 'order_notes')
  final String? orderNotes;
  @JsonKey(name: 'courier_name')
  final String? courierName;
  @JsonKey(name: 'courier_tracking_number')
  final String? courierTrackingNumber;
  @JsonKey(name: 'partial_dispatch_qty', fromJson: nullableIntFromJson)
  final int? partialDispatchQty;
  @JsonKey(fromJson: nullableDoubleFromJson)
  final double? latitude;
  @JsonKey(fromJson: nullableDoubleFromJson)
  final double? longitude;
  @JsonKey(name: 'offer_id')
  final String? offerId;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  const OrderModel({
    this.orderId = '',
    this.orderNumber = '',
    required this.orderDate,
    required this.orderType,
    this.partyId,
    this.distributorId,
    this.salesmanId,
    this.eventId,
    required this.orderStatus,
    required this.orderTotal,
    this.subtotal,
    this.discountTotal,
    this.appliedOffer,
    required this.orderItems,
    this.orderNotes,
    this.courierName,
    this.courierTrackingNumber,
    this.partialDispatchQty,
    this.latitude,
    this.longitude,
    this.offerId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);
  Map<String, dynamic> toJson() => _$OrderModelToJson(this);

  @override
  List<Object?> get props => [
    orderId,
    orderNumber,
    orderDate,
    orderType,
    partyId,
    distributorId,
    salesmanId,
    eventId,
    orderStatus,
    orderTotal,
    subtotal,
    discountTotal,
    appliedOffer,
    orderItems,
    orderNotes,
    courierName,
    courierTrackingNumber,
    partialDispatchQty,
    latitude,
    longitude,
    offerId,
    createdAt,
    updatedAt,
  ];
}

@JsonSerializable(explicitToJson: true)
class OrderItemModel extends Equatable {
  @JsonKey(name: 'product_id')
  final String productId;
  @JsonKey(name: 'model_no')
  final String? modelNo;
  @JsonKey(fromJson: intFromJson)
  final int quantity;
  @JsonKey(fromJson: doubleFromJson)
  final double price;
  @JsonKey(fromJson: nullableDoubleFromJson)
  final double? discount;
  @JsonKey(name: 'final_price', fromJson: nullableDoubleFromJson)
  final double? finalPrice;

  const OrderItemModel({
    required this.productId,
    this.modelNo,
    required this.quantity,
    required this.price,
    this.discount,
    this.finalPrice,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$OrderItemModelToJson(this);

  @override
  List<Object?> get props => [
    productId,
    modelNo,
    quantity,
    price,
    discount,
    finalPrice,
  ];

  OrderItemModel copyWith({
    String? productId,
    String? modelNo,
    int? quantity,
    double? price,
    double? discount,
    double? finalPrice,
  }) {
    return OrderItemModel(
      productId: productId ?? this.productId,
      modelNo: modelNo ?? this.modelNo,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      discount: discount ?? this.discount,
      finalPrice: finalPrice ?? this.finalPrice,
    );
  }
}
