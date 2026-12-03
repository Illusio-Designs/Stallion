import 'package:json_annotation/json_annotation.dart';

import '../../utils/parsers.dart';

part 'party_model.g.dart';

@JsonSerializable()
class PartyModel {
  @JsonKey(name: 'party_id', fromJson: stringFromJson)
  final String partyId;
  @JsonKey(name: 'party_name', fromJson: stringFromJson)
  final String partyName;
  @JsonKey(name: 'trade_name', fromJson: nullableStringFromJson)
  final String? tradeName;
  @JsonKey(name: 'contact_person', fromJson: nullableStringFromJson)
  final String? contactPerson;
  @JsonKey(fromJson: nullableStringFromJson)
  final String? email;
  @JsonKey(fromJson: nullableStringFromJson)
  final String? phone;
  @JsonKey(fromJson: nullableStringFromJson)
  final String? address;
  @JsonKey(name: 'billing_address', fromJson: nullableStringFromJson)
  final String? billingAddress;
  @JsonKey(name: 'billing_same_as_shipping')
  final bool billingSameAsShipping;
  @JsonKey(name: 'country_id', fromJson: nullableStringFromJson)
  final String? countryId;
  @JsonKey(name: 'state_id', fromJson: nullableStringFromJson)
  final String? stateId;
  @JsonKey(name: 'city_id', fromJson: nullableStringFromJson)
  final String? cityId;
  @JsonKey(name: 'zone_id', fromJson: nullableStringFromJson)
  final String? zoneId;
  @JsonKey(fromJson: nullableStringFromJson)
  final String? pincode;
  @JsonKey(fromJson: nullableStringFromJson)
  final String? gstin;
  @JsonKey(fromJson: nullableStringFromJson)
  final String? pan;
  @JsonKey(fromJson: nullableDoubleFromJson)
  final double? latitude;
  @JsonKey(fromJson: nullableDoubleFromJson)
  final double? longitude;
  @JsonKey(name: 'location_source', fromJson: nullableStringFromJson)
  final String? locationSource;
  @JsonKey(name: 'location_accuracy_m', fromJson: nullableDoubleFromJson)
  final double? locationAccuracyM;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_by', fromJson: stringFromJson)
  final String createdBy;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  @JsonKey(name: 'credit_days', fromJson: nullableIntFromJson)
  final int? creditDays;
  @JsonKey(name: 'prefered_courier', fromJson: nullableStringFromJson)
  final String? preferedCourier;
  @JsonKey(name: 'user_id', fromJson: stringFromJson)
  final String userId;
  @JsonKey(name: 'distributor_id', fromJson: nullableStringFromJson)
  final String? distributorId;
  @JsonKey(name: 'salesman_id', fromJson: nullableStringFromJson)
  final String? salesmanId;

  PartyModel({
    required this.partyId,
    required this.partyName,
    this.tradeName,
    this.contactPerson,
    this.email,
    this.phone,
    this.address,
    this.billingAddress,
    this.billingSameAsShipping = true,
    this.countryId,
    this.stateId,
    this.cityId,
    this.zoneId,
    this.pincode,
    this.gstin,
    this.pan,
    this.latitude,
    this.longitude,
    this.locationSource,
    this.locationAccuracyM,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.creditDays,
    this.preferedCourier,
    required this.userId,
    this.distributorId,
    this.salesmanId,
  });

  factory PartyModel.fromJson(Map<String, dynamic> json) =>
      _$PartyModelFromJson(json);
  Map<String, dynamic> toJson() => _$PartyModelToJson(this);

  bool get isLocationVerified => locationSource == 'verified';
}
