// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lens_color_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LensColorModel _$LensColorModelFromJson(Map<String, dynamic> json) =>
    LensColorModel(
      lensColorId: (json['lens_color_id'] as num).toInt(),
      lensColor: json['lens_color'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$LensColorModelToJson(LensColorModel instance) =>
    <String, dynamic>{
      'lens_color_id': instance.lensColorId,
      'lens_color': instance.lensColor,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
