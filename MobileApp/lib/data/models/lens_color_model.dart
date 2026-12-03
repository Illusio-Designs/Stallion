import 'package:json_annotation/json_annotation.dart';

part 'lens_color_model.g.dart';

@JsonSerializable()
class LensColorModel {
  @JsonKey(name: 'lens_color_id')
  final int lensColorId;
  @JsonKey(name: 'lens_color')
  final String lensColor;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  LensColorModel({
    required this.lensColorId,
    required this.lensColor,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LensColorModel.fromJson(Map<String, dynamic> json) =>
      _$LensColorModelFromJson(json);
  Map<String, dynamic> toJson() => _$LensColorModelToJson(this);
}
