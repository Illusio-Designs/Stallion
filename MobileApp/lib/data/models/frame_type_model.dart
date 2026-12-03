import 'package:json_annotation/json_annotation.dart';

part 'frame_type_model.g.dart';

@JsonSerializable()
class FrameTypeModel {
  @JsonKey(name: 'frame_type_id')
  final int frameTypeId;
  @JsonKey(name: 'frame_type')
  final String frameType;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  FrameTypeModel({
    required this.frameTypeId,
    required this.frameType,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FrameTypeModel.fromJson(Map<String, dynamic> json) =>
      _$FrameTypeModelFromJson(json);
  Map<String, dynamic> toJson() => _$FrameTypeModelToJson(this);
}
