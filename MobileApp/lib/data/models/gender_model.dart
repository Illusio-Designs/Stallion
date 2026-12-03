import 'package:json_annotation/json_annotation.dart';

part 'gender_model.g.dart';

@JsonSerializable()
class GenderModel {
  @JsonKey(name: 'gender_id')
  final int genderId;
  @JsonKey(name: 'gender_name')
  final String genderName;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  GenderModel({
    required this.genderId,
    required this.genderName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GenderModel.fromJson(Map<String, dynamic> json) =>
      _$GenderModelFromJson(json);
  Map<String, dynamic> toJson() => _$GenderModelToJson(this);
}
