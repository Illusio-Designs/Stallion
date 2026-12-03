// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => OrderModel(
  orderId: json['order_id'] as String? ?? '',
  orderNumber: json['order_number'] as String? ?? '',
  orderDate: DateTime.parse(json['order_date'] as String),
  orderType: $enumDecode(_$OrderTypeEnumMap, json['order_type']),
  partyId: json['party_id'] as String?,
  distributorId: json['distributor_id'] as String?,
  salesmanId: json['salesman_id'] as String?,
  eventId: json['event_id'] as String?,
  orderStatus: $enumDecode(_$OrderStatusEnumMap, json['order_status']),
  orderTotal: doubleFromJson(json['order_total']),
  subtotal: nullableDoubleFromJson(json['subtotal']),
  discountTotal: nullableDoubleFromJson(json['discount_total']),
  appliedOffer: json['applied_offer'] == null
      ? null
      : AppliedOfferModel.fromJson(
          json['applied_offer'] as Map<String, dynamic>,
        ),
  orderItems: _orderItemsFromJson(json['order_items']),
  orderNotes: json['order_notes'] as String?,
  courierName: json['courier_name'] as String?,
  courierTrackingNumber: json['courier_tracking_number'] as String?,
  partialDispatchQty: nullableIntFromJson(json['partial_dispatch_qty']),
  latitude: nullableDoubleFromJson(json['latitude']),
  longitude: nullableDoubleFromJson(json['longitude']),
  offerId: json['offer_id'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$OrderModelToJson(OrderModel instance) =>
    <String, dynamic>{
      'order_id': instance.orderId,
      'order_number': instance.orderNumber,
      'order_date': instance.orderDate.toIso8601String(),
      'order_type': _$OrderTypeEnumMap[instance.orderType]!,
      'party_id': instance.partyId,
      'distributor_id': instance.distributorId,
      'salesman_id': instance.salesmanId,
      'event_id': instance.eventId,
      'order_status': _$OrderStatusEnumMap[instance.orderStatus]!,
      'order_total': instance.orderTotal,
      'subtotal': instance.subtotal,
      'discount_total': instance.discountTotal,
      'applied_offer': instance.appliedOffer?.toJson(),
      'order_items': instance.orderItems.map((e) => e.toJson()).toList(),
      'order_notes': instance.orderNotes,
      'courier_name': instance.courierName,
      'courier_tracking_number': instance.courierTrackingNumber,
      'partial_dispatch_qty': instance.partialDispatchQty,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'offer_id': instance.offerId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

const _$OrderTypeEnumMap = {
  OrderType.partyOrder: 'party_order',
  OrderType.distributorOrder: 'distributor_order',
  OrderType.eventOrder: 'event_order',
  OrderType.visitOrder: 'visit_order',
  OrderType.whatsappOrder: 'whatsapp_order',
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.processed: 'processed',
  OrderStatus.cancelled: 'cancelled',
  OrderStatus.dispatched: 'dispatched',
  OrderStatus.partiallyDispatched: 'partially_dispatched',
  OrderStatus.holdByTray: 'hold_by_tray',
  OrderStatus.completed: 'completed',
};

OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    OrderItemModel(
      productId: json['product_id'] as String,
      modelNo: json['model_no'] as String?,
      quantity: intFromJson(json['quantity']),
      price: doubleFromJson(json['price']),
      discount: nullableDoubleFromJson(json['discount']),
      finalPrice: nullableDoubleFromJson(json['final_price']),
    );

Map<String, dynamic> _$OrderItemModelToJson(OrderItemModel instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'model_no': instance.modelNo,
      'quantity': instance.quantity,
      'price': instance.price,
      'discount': instance.discount,
      'final_price': instance.finalPrice,
    };
