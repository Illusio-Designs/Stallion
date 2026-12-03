import 'package:json_annotation/json_annotation.dart';

part 'shape_model.g.dart';

@JsonSerializable()
class ShapeModel {
  @JsonKey(name: 'shape_id')
  final int shapeId;
  @JsonKey(name: 'shape_name')
  final String shapeName;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  ShapeModel({
    required this.shapeId,
    required this.shapeName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ShapeModel.fromJson(Map<String, dynamic> json) =>
      _$ShapeModelFromJson(json);
  Map<String, dynamic> toJson() => _$ShapeModelToJson(this);
}
