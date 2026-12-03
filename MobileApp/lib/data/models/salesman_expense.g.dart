// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salesman_expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesmanExpenseModel _$SalesmanExpenseModelFromJson(
  Map<String, dynamic> json,
) => SalesmanExpenseModel(
  id: json['id'] as String,
  salesmanId: json['salesman_id'] as String,
  expenseDate: DateTime.parse(json['expense_date'] as String),
  expenseAmount: doubleFromJson(json['expense_amount']),
  expenseDescription: json['expense_description'] as String?,
  expenseType: $enumDecode(_$SalesmanExpenseTypeEnumMap, json['expense_type']),
  images: _imagesFromJson(json['images']),
  kilometers: doubleFromJson(json['kilometers']),
  status: $enumDecode(_$SalesmanExpenseStatusEnumMap, json['status']),
  remarks: json['remarks'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$SalesmanExpenseModelToJson(
  SalesmanExpenseModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'salesman_id': instance.salesmanId,
  'expense_date': instance.expenseDate.toIso8601String(),
  'expense_amount': instance.expenseAmount,
  'expense_description': instance.expenseDescription,
  'expense_type': _$SalesmanExpenseTypeEnumMap[instance.expenseType]!,
  'images': instance.images,
  'kilometers': instance.kilometers,
  'status': _$SalesmanExpenseStatusEnumMap[instance.status]!,
  'remarks': instance.remarks,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

const _$SalesmanExpenseTypeEnumMap = {
  SalesmanExpenseType.fuel: 'fuel',
  SalesmanExpenseType.hotel: 'hotel',
  SalesmanExpenseType.travel: 'travel',
  SalesmanExpenseType.other: 'other',
};

const _$SalesmanExpenseStatusEnumMap = {
  SalesmanExpenseStatus.pending: 'pending',
  SalesmanExpenseStatus.approved: 'approved',
  SalesmanExpenseStatus.rejected: 'rejected',
};
