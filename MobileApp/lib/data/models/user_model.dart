import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  @JsonKey(name: 'user_id')
  final String userId;
  final String? email;
  final String phone;
  @JsonKey(name: 'full_name')
  final String fullName;
  @JsonKey(defaultValue: '')
  final String address;
  @JsonKey(name: 'profile_image')
  final String? profileImage;
  @JsonKey(name: 'country_id')
  final String? countryId;
  @JsonKey(name: 'state_id')
  final String? stateId;
  @JsonKey(name: 'city_id')
  final String? cityId;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  @JsonKey(name: 'last_login')
  final DateTime? lastLogin;
  @JsonKey(name: 'role_id')
  final String roleId;

  UserModel({
    required this.userId,
    this.email,
    required this.phone,
    required this.fullName,
    required this.address,
    this.profileImage,
    this.countryId,
    this.stateId,
    this.cityId,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.lastLogin,
    required this.roleId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
