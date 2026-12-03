// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salesman_checkins.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesmanCheckInModel _$SalesmanCheckInModelFromJson(
  Map<String, dynamic> json,
) => SalesmanCheckInModel(
  id: json['id'] as String,
  salesmanId: json['salesman_id'] as String,
  checkInDate: DateTime.parse(json['check_in_date'] as String),
  partyId: json['party_id'] as String,
  contactPerson: json['contact_person'] as String,
  type: $enumDecode(_$SalesmanCheckInTypeEnumMap, json['type']),
  orderId: json['order_id'] as String?,
  inTime: DateTime.parse(json['in_time'] as String),
  outTime: DateTime.parse(json['out_time'] as String),
  nextVisitDate: DateTime.parse(json['next_visit_date'] as String),
  latitude: nullableDoubleFromJson(json['latitude']),
  longitude: nullableDoubleFromJson(json['longitude']),
  checkInRemarks: json['check_in_remarks'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$SalesmanCheckInModelToJson(
  SalesmanCheckInModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'salesman_id': instance.salesmanId,
  'check_in_date': instance.checkInDate.toIso8601String(),
  'party_id': instance.partyId,
  'contact_person': instance.contactPerson,
  'type': _$SalesmanCheckInTypeEnumMap[instance.type]!,
  'order_id': instance.orderId,
  'in_time': instance.inTime.toIso8601String(),
  'out_time': instance.outTime.toIso8601String(),
  'next_visit_date': instance.nextVisitDate.toIso8601String(),
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'check_in_remarks': instance.checkInRemarks,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

const _$SalesmanCheckInTypeEnumMap = {
  SalesmanCheckInType.visit: 'visit',
  SalesmanCheckInType.ordered: 'ordered',
};
