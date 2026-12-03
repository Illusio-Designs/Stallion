// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_role_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRoleModel _$UserRoleModelFromJson(Map<String, dynamic> json) =>
    UserRoleModel(
      userRoleId: json['user_role_id'] as String,
      userId: json['user_id'] as String,
      roleId: json['role_id'] as String,
      assignedAt: DateTime.parse(json['assigned_at'] as String),
      assignedBy: json['assigned_by'] as String?,
    );

Map<String, dynamic> _$UserRoleModelToJson(UserRoleModel instance) =>
    <String, dynamic>{
      'user_role_id': instance.userRoleId,
      'user_id': instance.userId,
      'role_id': instance.roleId,
      'assigned_at': instance.assignedAt.toIso8601String(),
      'assigned_by': instance.assignedBy,
    };
