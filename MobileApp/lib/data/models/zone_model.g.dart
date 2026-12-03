// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zone_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ZoneModel _$ZoneModelFromJson(Map<String, dynamic> json) => ZoneModel(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  cityId: json['city_id'] as String,
  stateId: json['state_id'] as String,
  countryId: json['country_id'] as String,
  isActive: json['is_active'] as bool,
  zoneCode: json['zone_code'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ZoneModelToJson(ZoneModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'city_id': instance.cityId,
  'state_id': instance.stateId,
  'country_id': instance.countryId,
  'is_active': instance.isActive,
  'zone_code': instance.zoneCode,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};
