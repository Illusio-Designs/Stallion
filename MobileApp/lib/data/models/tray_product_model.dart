import 'package:json_annotation/json_annotation.dart';

part 'tray_product_model.g.dart';

@JsonSerializable()
class TrayProductModel {
  final String id;
  @JsonKey(name: 'tray_id')
  final String trayId;
  @JsonKey(name: 'product_id')
  final String productId;
  final int qty;
  final String status;
  @JsonKey(name: 'assigned_at')
  final DateTime assignedAt;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  TrayProductModel({
    required this.id,
    required this.trayId,
    required this.productId,
    required this.qty,
    required this.status,
    required this.assignedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TrayProductModel.fromJson(Map<String, dynamic> json) =>
      _$TrayProductModelFromJson(json);
  Map<String, dynamic> toJson() => _$TrayProductModelToJson(this);
}
