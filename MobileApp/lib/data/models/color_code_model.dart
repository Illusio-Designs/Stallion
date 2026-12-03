import 'package:json_annotation/json_annotation.dart';

part 'color_code_model.g.dart';

@JsonSerializable()
class ColorCodeModel {
  @JsonKey(name: 'color_code_id')
  final int colorCodeId;
  @JsonKey(name: 'color_code')
  final String colorCode;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  ColorCodeModel({
    required this.colorCodeId,
    required this.colorCode,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ColorCodeModel.fromJson(Map<String, dynamic> json) =>
      _$ColorCodeModelFromJson(json);
  Map<String, dynamic> toJson() => _$ColorCodeModelToJson(this);
}
