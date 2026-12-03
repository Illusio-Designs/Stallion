import 'package:json_annotation/json_annotation.dart';

part 'user_role_response.g.dart';

@JsonSerializable()
class UserRoleResponse {
  @JsonKey(name: 'role_id')
  final String roleId;
  @JsonKey(name: 'role_name')
  final String? roleName;
  @JsonKey(name: 'role_description')
  final String? roleDescription;
  @JsonKey(name: 'assigned_at')
  final DateTime assignedAt;

  UserRoleResponse({
    required this.roleId,
    this.roleName,
    this.roleDescription,
    required this.assignedAt,
  });

  factory UserRoleResponse.fromJson(Map<String, dynamic> json) =>
      _$UserRoleResponseFromJson(json);
  Map<String, dynamic> toJson() => _$UserRoleResponseToJson(this);
}
