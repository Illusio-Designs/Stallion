import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

import '../../utils/parsers.dart';

part 'salesman_expense.g.dart';

@JsonEnum()
enum SalesmanExpenseType {
  @JsonValue('fuel')
  fuel,
  @JsonValue('hotel')
  hotel,
  @JsonValue('travel')
  travel,
  @JsonValue('other')
  other,
}

@JsonEnum()
enum SalesmanExpenseStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('approved')
  approved,
  @JsonValue('rejected')
  rejected,
}

@JsonSerializable()
class SalesmanExpenseModel {
  final String id;
  @JsonKey(name: 'salesman_id')
  final String salesmanId;
  @JsonKey(name: 'expense_date')
  final DateTime expenseDate;
  @JsonKey(name: 'expense_amount', fromJson: doubleFromJson)
  final double expenseAmount;
  @JsonKey(name: 'expense_description')
  final String? expenseDescription;
  @JsonKey(name: 'expense_type')
  final SalesmanExpenseType expenseType;
  @JsonKey(name: 'images', fromJson: _imagesFromJson)
  final List<String>? images;
  @JsonKey(name: 'kilometers', fromJson: doubleFromJson)
  final double? kilometers;
  final SalesmanExpenseStatus status;
  final String? remarks;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  SalesmanExpenseModel({
    required this.id,
    required this.salesmanId,
    required this.expenseDate,
    required this.expenseAmount,
    this.expenseDescription,
    required this.expenseType,
    this.images,
    this.kilometers,
    required this.status,
    this.remarks,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalesmanExpenseModel.fromJson(Map<String, dynamic> json) =>
      _$SalesmanExpenseModelFromJson(json);
  Map<String, dynamic> toJson() => _$SalesmanExpenseModelToJson(this);
}

List<String>? _imagesFromJson(dynamic value) {
  if (value == null) return null;
  if (value is List) {
    return value.map((e) => e.toString()).toList();
  }
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
      return [decoded.toString()];
    } catch (_) {
      return [trimmed];
    }
  }
  return null;
}
