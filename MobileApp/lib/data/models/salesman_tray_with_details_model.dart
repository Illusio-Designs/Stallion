import 'package:json_annotation/json_annotation.dart';

import 'tray_model.dart';

part 'salesman_tray_with_details_model.g.dart';

@JsonSerializable(explicitToJson: true)
class SalesmanTrayWithDetailsModel {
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
  @JsonKey(name: 'Tray')
  final TrayModel? tray;

  SalesmanTrayWithDetailsModel({
    required this.id,
    required this.salesmanId,
    required this.trayId,
    required this.assignedAt,
    required this.createdAt,
    required this.updatedAt,
    this.tray,
  });

  factory SalesmanTrayWithDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$SalesmanTrayWithDetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$SalesmanTrayWithDetailsModelToJson(this);
}
