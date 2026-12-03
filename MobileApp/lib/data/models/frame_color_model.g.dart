// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'frame_color_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FrameColorModel _$FrameColorModelFromJson(Map<String, dynamic> json) =>
    FrameColorModel(
      frameColorId: (json['frame_color_id'] as num).toInt(),
      frameColor: json['frame_color'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$FrameColorModelToJson(FrameColorModel instance) =>
    <String, dynamic>{
      'frame_color_id': instance.frameColorId,
      'frame_color': instance.frameColor,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
