import 'package:json_annotation/json_annotation.dart';

part 'cities_model.g.dart';

@JsonSerializable()
class CitiesModel {
  final String id;
  final String name;
  @JsonKey(name: 'state_id')
  final String stateId;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  CitiesModel({
    required this.id,
    required this.name,
    required this.stateId,
    required this.isActive,
    this.updatedAt,
  });

  factory CitiesModel.fromJson(Map<String, dynamic> json) =>
      _$CitiesModelFromJson(json);
  Map<String, dynamic> toJson() => _$CitiesModelToJson(this);
}
