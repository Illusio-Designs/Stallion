import 'package:json_annotation/json_annotation.dart';

part 'lens_material_model.g.dart';

@JsonSerializable()
class LensMaterialModel {
  @JsonKey(name: 'lens_material_id')
  final int lensMaterialId;
  @JsonKey(name: 'lens_material')
  final String lensMaterial;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  LensMaterialModel({
    required this.lensMaterialId,
    required this.lensMaterial,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LensMaterialModel.fromJson(Map<String, dynamic> json) =>
      _$LensMaterialModelFromJson(json);
  Map<String, dynamic> toJson() => _$LensMaterialModelToJson(this);
}
