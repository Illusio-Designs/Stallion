// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  userId: json['user_id'] as String,
  email: json['email'] as String?,
  phone: json['phone'] as String,
  fullName: json['full_name'] as String,
  address: json['address'] as String? ?? '',
  profileImage: json['profile_image'] as String?,
  countryId: json['country_id'] as String?,
  stateId: json['state_id'] as String?,
  cityId: json['city_id'] as String?,
  isActive: json['is_active'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  lastLogin: json['last_login'] == null
      ? null
      : DateTime.parse(json['last_login'] as String),
  roleId: json['role_id'] as String,
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'user_id': instance.userId,
  'email': instance.email,
  'phone': instance.phone,
  'full_name': instance.fullName,
  'address': instance.address,
  'profile_image': instance.profileImage,
  'country_id': instance.countryId,
  'state_id': instance.stateId,
  'city_id': instance.cityId,
  'is_active': instance.isActive,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'last_login': instance.lastLogin?.toIso8601String(),
  'role_id': instance.roleId,
};
