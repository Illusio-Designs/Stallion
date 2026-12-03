import 'package:json_annotation/json_annotation.dart';

part 'salesman_model.g.dart';

@JsonSerializable()
class SalesmanModel {
  @JsonKey(name: 'salesman_id')
  final String salesmanId;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'employee_code')
  final String employeeCode;
  final String phone;
  @JsonKey(name: 'alternate_phone')
  final String? alternatePhone;
  final String? email;
  @JsonKey(name: 'full_name')
  final String fullName;
  @JsonKey(name: 'reporting_manager')
  final String? reportingManager;
  final String? address;
  @JsonKey(name: 'country_id')
  final String? countryId;
  @JsonKey(name: 'state_id')
  final String? stateId;
  @JsonKey(name: 'city_id')
  final String? cityId;
  @JsonKey(name: 'zone_preference')
  final String? zonePreference;
  @JsonKey(name: 'pan_card_url')
  final String? panCardUrl;
  @JsonKey(name: 'aadhar_card_url')
  final String? aadharCardUrl;
  @JsonKey(name: 'cancel_cheque_url')
  final String? cancelChequeUrl;
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  @JsonKey(name: 'joining_date')
  final DateTime? joiningDate;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_by')
  final String createdBy;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  SalesmanModel({
    required this.salesmanId,
    required this.userId,
    required this.employeeCode,
    required this.phone,
    this.alternatePhone,
    this.email,
    required this.fullName,
    this.reportingManager,
    this.address,
    this.countryId,
    this.stateId,
    this.cityId,
    this.zonePreference,
    this.panCardUrl,
    this.aadharCardUrl,
    this.cancelChequeUrl,
    this.photoUrl,
    this.joiningDate,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalesmanModel.fromJson(Map<String, dynamic> json) =>
      _$SalesmanModelFromJson(json);
  Map<String, dynamic> toJson() => _$SalesmanModelToJson(this);
}
