import 'package:json_annotation/json_annotation.dart';

part 'frame_color_model.g.dart';

@JsonSerializable()
class FrameColorModel {
  @JsonKey(name: 'frame_color_id')
  final int frameColorId;
  @JsonKey(name: 'frame_color')
  final String frameColor;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  FrameColorModel({
    required this.frameColorId,
    required this.frameColor,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FrameColorModel.fromJson(Map<String, dynamic> json) =>
      _$FrameColorModelFromJson(json);
  Map<String, dynamic> toJson() => _$FrameColorModelToJson(this);
}
