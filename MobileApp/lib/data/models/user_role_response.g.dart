// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_role_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRoleResponse _$UserRoleResponseFromJson(Map<String, dynamic> json) =>
    UserRoleResponse(
      roleId: json['role_id'] as String,
      roleName: json['role_name'] as String?,
      roleDescription: json['role_description'] as String?,
      assignedAt: DateTime.parse(json['assigned_at'] as String),
    );

Map<String, dynamic> _$UserRoleResponseToJson(UserRoleResponse instance) =>
    <String, dynamic>{
      'role_id': instance.roleId,
      'role_name': instance.roleName,
      'role_description': instance.roleDescription,
      'assigned_at': instance.assignedAt.toIso8601String(),
    };
