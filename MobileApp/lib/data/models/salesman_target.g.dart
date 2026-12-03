// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salesman_target.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesmanTargetModel _$SalesmanTargetModelFromJson(Map<String, dynamic> json) =>
    SalesmanTargetModel(
      id: json['id'] as String,
      salesmanId: json['salesman_id'] as String,
      targetAmount: doubleFromJson(json['target_amount']),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      orderType: $enumDecodeNullable(_$OrderTypeEnumMap, json['order_type']),
      targetStatus: $enumDecode(
        _$SalesmanTargetStatusEnumMap,
        json['target_status'],
      ),
      targetDescription: json['target_description'] as String?,
      targetRemarks: json['target_remarks'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      completedAmount: doubleFromJson(json['completed_amount']),
    );

Map<String, dynamic> _$SalesmanTargetModelToJson(
  SalesmanTargetModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'salesman_id': instance.salesmanId,
  'target_amount': instance.targetAmount,
  'start_date': instance.startDate.toIso8601String(),
  'end_date': instance.endDate.toIso8601String(),
  'order_type': _$OrderTypeEnumMap[instance.orderType],
  'target_status': _$SalesmanTargetStatusEnumMap[instance.targetStatus]!,
  'target_description': instance.targetDescription,
  'target_remarks': instance.targetRemarks,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'completed_amount': instance.completedAmount,
};

const _$OrderTypeEnumMap = {
  OrderType.partyOrder: 'party_order',
  OrderType.distributorOrder: 'distributor_order',
  OrderType.eventOrder: 'event_order',
  OrderType.visitOrder: 'visit_order',
  OrderType.whatsappOrder: 'whatsapp_order',
};

const _$SalesmanTargetStatusEnumMap = {
  SalesmanTargetStatus.pending: 'pending',
  SalesmanTargetStatus.completed: 'completed',
  SalesmanTargetStatus.cancelled: 'cancelled',
};
