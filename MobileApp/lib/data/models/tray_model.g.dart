// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tray_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrayModel _$TrayModelFromJson(Map<String, dynamic> json) => TrayModel(
  trayId: json['tray_id'] as String,
  trayName: json['tray_name'] as String,
  trayStatus: json['tray_status'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$TrayModelToJson(TrayModel instance) => <String, dynamic>{
  'tray_id': instance.trayId,
  'tray_name': instance.trayName,
  'tray_status': instance.trayStatus,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};
