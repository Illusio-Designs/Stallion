// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cities_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CitiesModel _$CitiesModelFromJson(Map<String, dynamic> json) => CitiesModel(
  id: json['id'] as String,
  name: json['name'] as String,
  stateId: json['state_id'] as String,
  isActive: json['is_active'] as bool,
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$CitiesModelToJson(CitiesModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'state_id': instance.stateId,
      'is_active': instance.isActive,
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
