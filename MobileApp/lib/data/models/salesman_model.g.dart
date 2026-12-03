// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salesman_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesmanModel _$SalesmanModelFromJson(Map<String, dynamic> json) =>
    SalesmanModel(
      salesmanId: json['salesman_id'] as String,
      userId: json['user_id'] as String,
      employeeCode: json['employee_code'] as String,
      phone: json['phone'] as String,
      alternatePhone: json['alternate_phone'] as String?,
      email: json['email'] as String?,
      fullName: json['full_name'] as String,
      reportingManager: json['reporting_manager'] as String?,
      address: json['address'] as String?,
      countryId: json['country_id'] as String?,
      stateId: json['state_id'] as String?,
      cityId: json['city_id'] as String?,
      zonePreference: json['zone_preference'] as String?,
      panCardUrl: json['pan_card_url'] as String?,
      aadharCardUrl: json['aadhar_card_url'] as String?,
      cancelChequeUrl: json['cancel_cheque_url'] as String?,
      photoUrl: json['photo_url'] as String?,
      joiningDate: json['joining_date'] == null
          ? null
          : DateTime.parse(json['joining_date'] as String),
      isActive: json['is_active'] as bool,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$SalesmanModelToJson(SalesmanModel instance) =>
    <String, dynamic>{
      'salesman_id': instance.salesmanId,
      'user_id': instance.userId,
      'employee_code': instance.employeeCode,
      'phone': instance.phone,
      'alternate_phone': instance.alternatePhone,
      'email': instance.email,
      'full_name': instance.fullName,
      'reporting_manager': instance.reportingManager,
      'address': instance.address,
      'country_id': instance.countryId,
      'state_id': instance.stateId,
      'city_id': instance.cityId,
      'zone_preference': instance.zonePreference,
      'pan_card_url': instance.panCardUrl,
      'aadhar_card_url': instance.aadharCardUrl,
      'cancel_cheque_url': instance.cancelChequeUrl,
      'photo_url': instance.photoUrl,
      'joining_date': instance.joiningDate?.toIso8601String(),
      'is_active': instance.isActive,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
