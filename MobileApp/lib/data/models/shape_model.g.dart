// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shape_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShapeModel _$ShapeModelFromJson(Map<String, dynamic> json) => ShapeModel(
  shapeId: (json['shape_id'] as num).toInt(),
  shapeName: json['shape_name'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ShapeModelToJson(ShapeModel instance) =>
    <String, dynamic>{
      'shape_id': instance.shapeId,
      'shape_name': instance.shapeName,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
