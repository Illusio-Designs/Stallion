// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lens_material_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LensMaterialModel _$LensMaterialModelFromJson(Map<String, dynamic> json) =>
    LensMaterialModel(
      lensMaterialId: (json['lens_material_id'] as num).toInt(),
      lensMaterial: json['lens_material'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$LensMaterialModelToJson(LensMaterialModel instance) =>
    <String, dynamic>{
      'lens_material_id': instance.lensMaterialId,
      'lens_material': instance.lensMaterial,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
