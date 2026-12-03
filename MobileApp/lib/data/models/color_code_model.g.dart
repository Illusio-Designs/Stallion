// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'color_code_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ColorCodeModel _$ColorCodeModelFromJson(Map<String, dynamic> json) =>
    ColorCodeModel(
      colorCodeId: (json['color_code_id'] as num).toInt(),
      colorCode: json['color_code'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$ColorCodeModelToJson(ColorCodeModel instance) =>
    <String, dynamic>{
      'color_code_id': instance.colorCodeId,
      'color_code': instance.colorCode,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
