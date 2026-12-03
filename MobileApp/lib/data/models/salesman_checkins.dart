import 'package:json_annotation/json_annotation.dart';

import '../../utils/parsers.dart';

part 'salesman_checkins.g.dart';

enum SalesmanCheckInType {
  @JsonValue('visit')
  visit,
  @JsonValue('ordered')
  ordered,
}

@JsonSerializable()
class SalesmanCheckInModel {
  final String id;

  @JsonKey(name: 'salesman_id')
  final String salesmanId;

  @JsonKey(name: 'check_in_date')
  final DateTime checkInDate;

  @JsonKey(name: 'party_id')
  final String partyId;

  @JsonKey(name: 'contact_person')
  final String contactPerson;

  final SalesmanCheckInType type;

  @JsonKey(name: 'order_id')
  final String? orderId;

  @JsonKey(name: 'in_time')
  final DateTime inTime;

  @JsonKey(name: 'out_time')
  final DateTime outTime;

  @JsonKey(name: 'next_visit_date')
  final DateTime nextVisitDate;

  @JsonKey(name: 'latitude', fromJson: nullableDoubleFromJson)
  final double? latitude;

  @JsonKey(name: 'longitude', fromJson: nullableDoubleFromJson)
  final double? longitude;

  @JsonKey(name: 'check_in_remarks')
  final String? checkInRemarks;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  SalesmanCheckInModel({
    required this.id,
    required this.salesmanId,
    required this.checkInDate,
    required this.partyId,
    required this.contactPerson,
    required this.type,
    this.orderId,
    required this.inTime,
    required this.outTime,
    required this.nextVisitDate,
    this.latitude,
    this.longitude,
    this.checkInRemarks,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalesmanCheckInModel.fromJson(Map<String, dynamic> json) =>
      _$SalesmanCheckInModelFromJson(json);

  Map<String, dynamic> toJson() => _$SalesmanCheckInModelToJson(this);
}
