import 'package:json_annotation/json_annotation.dart';

part 'tray_model.g.dart';

@JsonSerializable()
class TrayModel {
  @JsonKey(name: 'tray_id')
  final String trayId;
  @JsonKey(name: 'tray_name')
  final String trayName;
  @JsonKey(name: 'tray_status')
  final String trayStatus;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  TrayModel({
    required this.trayId,
    required this.trayName,
    required this.trayStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TrayModel.fromJson(Map<String, dynamic> json) =>
      _$TrayModelFromJson(json);
  Map<String, dynamic> toJson() => _$TrayModelToJson(this);
}
