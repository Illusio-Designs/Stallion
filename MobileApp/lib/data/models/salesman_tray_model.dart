import 'package:json_annotation/json_annotation.dart';

part 'salesman_tray_model.g.dart';

@JsonSerializable()
class SalesmanTrayModel {
  final String id;
  @JsonKey(name: 'salesman_id')
  final String salesmanId;
  @JsonKey(name: 'tray_id')
  final String trayId;
  @JsonKey(name: 'assigned_at')
  final DateTime assignedAt;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  SalesmanTrayModel({
    required this.id,
    required this.salesmanId,
    required this.trayId,
    required this.assignedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalesmanTrayModel.fromJson(Map<String, dynamic> json) =>
      _$SalesmanTrayModelFromJson(json);
  Map<String, dynamic> toJson() => _$SalesmanTrayModelToJson(this);
}
