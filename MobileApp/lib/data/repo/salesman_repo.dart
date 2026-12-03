import 'dart:io';

import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/salesman_api_service.dart';
import '../api/salesman_expense_api_service.dart';
import '../models/salesman_expense.dart';
import '../models/salesman_model.dart';

class SalesmanRepo {
  final SharedPrefService sharedPrefService;
  final SalesmanApiService salesmanApiService;
  final SalesmanExpenseApiService salesmanExpenseApiService;
  SalesmanRepo({
    required this.sharedPrefService,
    required this.salesmanApiService,
    required this.salesmanExpenseApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  SalesmanModel? _salesman;
  SalesmanModel? get salesman => _salesman;

  List<SalesmanExpenseModel> _salesmanExpenses = [];
  List<SalesmanExpenseModel> get salesmanExpenses => _salesmanExpenses;

  Future<SalesmanModel?> getSalesmen() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await salesmanApiService.getSalesmen(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _salesman = response.data!;
      return _salesman;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<List<SalesmanExpenseModel>> getSalesmanExpenses() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _salesmanExpenses;
    }
    final response = await salesmanExpenseApiService.getSalesmanExpenses(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _salesmanExpenses = response.data!;
      return _salesmanExpenses;
    } else {
      _errorMessage = response.errorMessage;
      return _salesmanExpenses;
    }
  }

  Future<SalesmanExpenseModel?> createSalesmanExpense({
    required DateTime expenseDate,
    required double expenseAmount,
    String? expenseDescription,
    required SalesmanExpenseType expenseType,
    List<String>? images,
    double? kilometers,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await salesmanExpenseApiService.createSalesmanExpense(
      accessToken: accessToken,
      expenseDate: expenseDate,
      expenseAmount: expenseAmount,
      expenseDescription: expenseDescription,
      expenseType: expenseType,
      images: images,
      kilometers: kilometers,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _salesmanExpenses.add(response.data!);
      return response.data;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<bool> updateSalesmanExpense({
    required String expenseId,
    required DateTime expenseDate,
    required double expenseAmount,
    String? expenseDescription,
    required SalesmanExpenseType expenseType,
    List<String>? images,
    double? kilometers,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await salesmanExpenseApiService.updateSalesmanExpense(
      expenseId: expenseId,
      accessToken: accessToken,
      expenseDate: expenseDate,
      expenseAmount: expenseAmount,
      expenseDescription: expenseDescription,
      expenseType: expenseType,
      images: images,
      kilometers: kilometers,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      final idx = _salesmanExpenses.indexWhere((e) => e.id == expenseId);
      if (idx >= 0) {
        _salesmanExpenses[idx] = response.data!;
      } else {
        _salesmanExpenses = await getSalesmanExpenses();
      }
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  Future<bool> deleteSalesmanExpense(String expenseId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await salesmanExpenseApiService.deleteSalesmanExpense(
      expenseId: expenseId,
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success) {
      _salesmanExpenses.removeWhere((e) => e.id == expenseId);
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  Future<List<String>> uploadImages({required List<File> imageFiles}) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return [];
    }
    final response = await salesmanExpenseApiService.uploadImages(
      accessToken: accessToken,
      imageFiles: imageFiles,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return response.data!;
    } else {
      _errorMessage = response.errorMessage;
      return [];
    }
  }
}
