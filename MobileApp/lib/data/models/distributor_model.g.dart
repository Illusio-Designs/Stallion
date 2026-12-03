// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'distributor_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DistributorModel _$DistributorModelFromJson(Map<String, dynamic> json) =>
    DistributorModel(
      distributorId: json['distributor_id'] as String,
      distributorName: json['distributor_name'] as String,
      tradeName: json['trade_name'] as String?,
      contactPerson: json['contact_person'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      countryId: json['country_id'] as String?,
      stateId: json['state_id'] as String?,
      cityId: json['city_id'] as String?,
      pincode: json['pincode'] as String?,
      gstin: json['gstin'] as String?,
      pan: json['pan'] as String?,
      territory: json['territory'] as String?,
      commissionRate: nullableDoubleFromJson(json['commission_rate']),
      isActive: json['is_active'] as bool,
      userId: json['user_id'] as String,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$DistributorModelToJson(DistributorModel instance) =>
    <String, dynamic>{
      'distributor_id': instance.distributorId,
      'distributor_name': instance.distributorName,
      'trade_name': instance.tradeName,
      'contact_person': instance.contactPerson,
      'email': instance.email,
      'phone': instance.phone,
      'address': instance.address,
      'country_id': instance.countryId,
      'state_id': instance.stateId,
      'city_id': instance.cityId,
      'pincode': instance.pincode,
      'gstin': instance.gstin,
      'pan': instance.pan,
      'territory': instance.territory,
      'commission_rate': instance.commissionRate,
      'is_active': instance.isActive,
      'user_id': instance.userId,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
