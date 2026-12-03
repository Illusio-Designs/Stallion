import 'package:json_annotation/json_annotation.dart';

import '../../utils/parsers.dart';

part 'distributor_model.g.dart';

@JsonSerializable()
class DistributorModel {
  @JsonKey(name: 'distributor_id')
  final String distributorId;
  @JsonKey(name: 'distributor_name')
  final String distributorName;
  @JsonKey(name: 'trade_name')
  final String? tradeName;
  @JsonKey(name: 'contact_person')
  final String? contactPerson;
  final String? email;
  final String? phone;
  final String? address;
  @JsonKey(name: 'country_id')
  final String? countryId;
  @JsonKey(name: 'state_id')
  final String? stateId;
  @JsonKey(name: 'city_id')
  final String? cityId;
  final String? pincode;
  final String? gstin;
  final String? pan;
  final String? territory;
  @JsonKey(name: 'commission_rate', fromJson: nullableDoubleFromJson)
  final double? commissionRate;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'created_by')
  final String createdBy;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  DistributorModel({
    required this.distributorId,
    required this.distributorName,
    this.tradeName,
    this.contactPerson,
    this.email,
    this.phone,
    this.address,
    this.countryId,
    this.stateId,
    this.cityId,
    this.pincode,
    this.gstin,
    this.pan,
    this.territory,
    this.commissionRate,
    required this.isActive,
    required this.userId,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DistributorModel.fromJson(Map<String, dynamic> json) =>
      _$DistributorModelFromJson(json);
  Map<String, dynamic> toJson() => _$DistributorModelToJson(this);
}
