// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoleModel _$RoleModelFromJson(Map<String, dynamic> json) => RoleModel(
  roleId: json['role_id'] as String,
  roleName: json['role_name'] as String,
  description: json['description'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  isOfficeRole: json['is_office_role'] as bool,
);

Map<String, dynamic> _$RoleModelToJson(RoleModel instance) => <String, dynamic>{
  'role_id': instance.roleId,
  'role_name': instance.roleName,
  'description': instance.description,
  'created_at': instance.createdAt.toIso8601String(),
  'is_office_role': instance.isOfficeRole,
};
