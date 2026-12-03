// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'frame_type_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FrameTypeModel _$FrameTypeModelFromJson(Map<String, dynamic> json) =>
    FrameTypeModel(
      frameTypeId: (json['frame_type_id'] as num).toInt(),
      frameType: json['frame_type'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$FrameTypeModelToJson(FrameTypeModel instance) =>
    <String, dynamic>{
      'frame_type_id': instance.frameTypeId,
      'frame_type': instance.frameType,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
