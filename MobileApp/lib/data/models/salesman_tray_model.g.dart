// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salesman_tray_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesmanTrayModel _$SalesmanTrayModelFromJson(Map<String, dynamic> json) =>
    SalesmanTrayModel(
      id: json['id'] as String,
      salesmanId: json['salesman_id'] as String,
      trayId: json['tray_id'] as String,
      assignedAt: DateTime.parse(json['assigned_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$SalesmanTrayModelToJson(SalesmanTrayModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'salesman_id': instance.salesmanId,
      'tray_id': instance.trayId,
      'assigned_at': instance.assignedAt.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
