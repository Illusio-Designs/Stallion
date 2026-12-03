import 'package:json_annotation/json_annotation.dart';

import '../../utils/parsers.dart';
import 'order_model.dart';

part 'salesman_target.g.dart';

@JsonEnum()
enum SalesmanTargetStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('completed')
  completed,
  @JsonValue('cancelled')
  cancelled,
}

@JsonSerializable()
class SalesmanTargetModel {
  final String id;

  @JsonKey(name: 'salesman_id')
  final String salesmanId;

  @JsonKey(name: 'target_amount', fromJson: doubleFromJson)
  final double targetAmount;

  @JsonKey(name: 'start_date')
  final DateTime startDate;

  @JsonKey(name: 'end_date')
  final DateTime endDate;

  @JsonKey(name: 'order_type')
  final OrderType? orderType;

  @JsonKey(name: 'target_status')
  final SalesmanTargetStatus targetStatus;

  @JsonKey(name: 'target_description')
  final String? targetDescription;

  @JsonKey(name: 'target_remarks')
  final String? targetRemarks;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  @JsonKey(name: 'completed_amount', fromJson: doubleFromJson)
  final double? completedAmount;

  SalesmanTargetModel({
    required this.id,
    required this.salesmanId,
    required this.targetAmount,
    required this.startDate,
    required this.endDate,
    this.orderType,
    required this.targetStatus,
    this.targetDescription,
    this.targetRemarks,
    required this.createdAt,
    required this.updatedAt,
    this.completedAmount,
  });

  factory SalesmanTargetModel.fromJson(Map<String, dynamic> json) =>
      _$SalesmanTargetModelFromJson(json);

  Map<String, dynamic> toJson() => _$SalesmanTargetModelToJson(this);
}
