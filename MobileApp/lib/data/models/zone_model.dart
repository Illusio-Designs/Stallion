import 'package:json_annotation/json_annotation.dart';

part 'zone_model.g.dart';

@JsonSerializable()
class ZoneModel {
  final String id;
  final String name;
  final String? description;
  @JsonKey(name: 'city_id')
  final String cityId;
  @JsonKey(name: 'state_id')
  final String stateId;
  @JsonKey(name: 'country_id')
  final String countryId;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'zone_code')
  final String? zoneCode;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  ZoneModel({
    required this.id,
    required this.name,
    this.description,
    required this.cityId,
    required this.stateId,
    required this.countryId,
    required this.isActive,
    this.zoneCode,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ZoneModel.fromJson(Map<String, dynamic> json) =>
      _$ZoneModelFromJson(json);
  Map<String, dynamic> toJson() => _$ZoneModelToJson(this);
}
