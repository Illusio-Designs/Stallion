// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'frame_material_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FrameMaterialModel _$FrameMaterialModelFromJson(Map<String, dynamic> json) =>
    FrameMaterialModel(
      frameMaterialId: (json['frame_material_id'] as num).toInt(),
      frameMaterial: json['frame_material'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$FrameMaterialModelToJson(FrameMaterialModel instance) =>
    <String, dynamic>{
      'frame_material_id': instance.frameMaterialId,
      'frame_material': instance.frameMaterial,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
