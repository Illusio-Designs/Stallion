import 'package:json_annotation/json_annotation.dart';

part 'frame_material_model.g.dart';

@JsonSerializable()
class FrameMaterialModel {
  @JsonKey(name: 'frame_material_id')
  final int frameMaterialId;
  @JsonKey(name: 'frame_material')
  final String frameMaterial;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  FrameMaterialModel({
    required this.frameMaterialId,
    required this.frameMaterial,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FrameMaterialModel.fromJson(Map<String, dynamic> json) =>
      _$FrameMaterialModelFromJson(json);
  Map<String, dynamic> toJson() => _$FrameMaterialModelToJson(this);
}
