import 'package:json_annotation/json_annotation.dart';

part 'role_model.g.dart';

@JsonSerializable()
class RoleModel {
  @JsonKey(name: 'role_id')
  final String roleId;
  @JsonKey(name: 'role_name')
  final String roleName;
  final String? description;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'is_office_role')
  final bool isOfficeRole;

  RoleModel({
    required this.roleId,
    required this.roleName,
    this.description,
    required this.createdAt,
    required this.isOfficeRole,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) =>
      _$RoleModelFromJson(json);
  Map<String, dynamic> toJson() => _$RoleModelToJson(this);
}
