// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'party_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PartyModel _$PartyModelFromJson(Map<String, dynamic> json) => PartyModel(
  partyId: stringFromJson(json['party_id']),
  partyName: stringFromJson(json['party_name']),
  tradeName: nullableStringFromJson(json['trade_name']),
  contactPerson: nullableStringFromJson(json['contact_person']),
  email: nullableStringFromJson(json['email']),
  phone: nullableStringFromJson(json['phone']),
  address: nullableStringFromJson(json['address']),
  billingAddress: nullableStringFromJson(json['billing_address']),
  billingSameAsShipping: json['billing_same_as_shipping'] as bool? ?? true,
  countryId: nullableStringFromJson(json['country_id']),
  stateId: nullableStringFromJson(json['state_id']),
  cityId: nullableStringFromJson(json['city_id']),
  zoneId: nullableStringFromJson(json['zone_id']),
  pincode: nullableStringFromJson(json['pincode']),
  gstin: nullableStringFromJson(json['gstin']),
  pan: nullableStringFromJson(json['pan']),
  latitude: nullableDoubleFromJson(json['latitude']),
  longitude: nullableDoubleFromJson(json['longitude']),
  locationSource: nullableStringFromJson(json['location_source']),
  locationAccuracyM: nullableDoubleFromJson(json['location_accuracy_m']),
  isActive: json['is_active'] as bool,
  createdBy: stringFromJson(json['created_by']),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  creditDays: nullableIntFromJson(json['credit_days']),
  preferedCourier: nullableStringFromJson(json['prefered_courier']),
  userId: stringFromJson(json['user_id']),
  distributorId: nullableStringFromJson(json['distributor_id']),
  salesmanId: nullableStringFromJson(json['salesman_id']),
);

Map<String, dynamic> _$PartyModelToJson(PartyModel instance) =>
    <String, dynamic>{
      'party_id': instance.partyId,
      'party_name': instance.partyName,
      'trade_name': instance.tradeName,
      'contact_person': instance.contactPerson,
      'email': instance.email,
      'phone': instance.phone,
      'address': instance.address,
      'billing_address': instance.billingAddress,
      'billing_same_as_shipping': instance.billingSameAsShipping,
      'country_id': instance.countryId,
      'state_id': instance.stateId,
      'city_id': instance.cityId,
      'zone_id': instance.zoneId,
      'pincode': instance.pincode,
      'gstin': instance.gstin,
      'pan': instance.pan,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'location_source': instance.locationSource,
      'location_accuracy_m': instance.locationAccuracyM,
      'is_active': instance.isActive,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'credit_days': instance.creditDays,
      'prefered_courier': instance.preferedCourier,
      'user_id': instance.userId,
      'distributor_id': instance.distributorId,
      'salesman_id': instance.salesmanId,
    };
