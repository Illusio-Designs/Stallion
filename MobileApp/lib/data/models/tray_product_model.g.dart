// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tray_product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrayProductModel _$TrayProductModelFromJson(Map<String, dynamic> json) =>
    TrayProductModel(
      id: json['id'] as String,
      trayId: json['tray_id'] as String,
      productId: json['product_id'] as String,
      qty: (json['qty'] as num).toInt(),
      status: json['status'] as String,
      assignedAt: DateTime.parse(json['assigned_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$TrayProductModelToJson(TrayProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tray_id': instance.trayId,
      'product_id': instance.productId,
      'qty': instance.qty,
      'status': instance.status,
      'assigned_at': instance.assignedAt.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
