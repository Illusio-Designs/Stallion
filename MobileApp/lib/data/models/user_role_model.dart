import 'package:json_annotation/json_annotation.dart';

part 'user_role_model.g.dart';

@JsonSerializable()
class UserRoleModel {
  @JsonKey(name: 'user_role_id')
  final String userRoleId;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'role_id')
  final String roleId;
  @JsonKey(name: 'assigned_at')
  final DateTime assignedAt;
  @JsonKey(name: 'assigned_by')
  final String? assignedBy;

  UserRoleModel({
    required this.userRoleId,
    required this.userId,
    required this.roleId,
    required this.assignedAt,
    this.assignedBy,
  });

  factory UserRoleModel.fromJson(Map<String, dynamic> json) =>
      _$UserRoleModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserRoleModelToJson(this);
}
