import 'dart:io';

import 'package:dio/dio.dart';

import '../../constants/api_routes.dart';
import '../models/salesman_expense.dart';
import 'api_service.dart';
import 'api_task.dart';

class SalesmanExpenseApiService extends ApiService {
  Future<ApiTask<List<SalesmanExpenseModel>>> getSalesmanExpenses({
    required String accessToken,
  }) async {
    ApiTask<List<SalesmanExpenseModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.salesmanExpensesRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map((e) =>
                SalesmanExpenseModel.fromJson(e as Map<String, dynamic>))
            .toList();
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<SalesmanExpenseModel>> createSalesmanExpense({
    required String accessToken,
    required DateTime expenseDate,
    required double expenseAmount,
    String? expenseDescription,
    required SalesmanExpenseType expenseType,
    List<String>? images,
    double? kilometers,
  }) async {
    ApiTask<SalesmanExpenseModel> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{
        'expense_date': expenseDate.toIso8601String(),
        'expense_amount': expenseAmount,
        'expense_type': expenseType.name,
        'images': images ?? [],
      };
      if (expenseDescription != null && expenseDescription.isNotEmpty) {
        body['expense_description'] = expenseDescription;
      }
      if (kilometers != null) {
        body['kilometers'] = kilometers;
      }

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.salesmanExpensesRoute,
        ApiRequestType.post,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = SalesmanExpenseModel.fromJson(response.data!);
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<SalesmanExpenseModel>> updateSalesmanExpense({
    required String expenseId,
    required String accessToken,
    required DateTime expenseDate,
    required double expenseAmount,
    String? expenseDescription,
    required SalesmanExpenseType expenseType,
    List<String>? images,
    double? kilometers,
  }) async {
    ApiTask<SalesmanExpenseModel> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{
        'expense_date': expenseDate.toIso8601String(),
        'expense_amount': expenseAmount,
        'expense_type': expenseType.name,
        'images': images ?? [],
      };
      if (expenseDescription != null && expenseDescription.isNotEmpty) {
        body['expense_description'] = expenseDescription;
      }
      if (kilometers != null) {
        body['kilometers'] = kilometers;
      }

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.salesmanExpenseByIdRoute(expenseId),
        ApiRequestType.put,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = SalesmanExpenseModel.fromJson(response.data!);
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<void>> deleteSalesmanExpense({
    required String expenseId,
    required String accessToken,
  }) async {
    ApiTask<void> task = ApiTask.empty();
    try {
      final response = await sendReq<void>(
        ApiRoutes.salesmanExpenseByIdRoute(expenseId),
        ApiRequestType.delete,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success) {
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<List<String>>> uploadImages({
    required String accessToken,
    required List<File> imageFiles,
  }) async {
    ApiTask<List<String>> task = ApiTask.empty();
    if (imageFiles.isEmpty) {
      task.data = [];
      task.status = ApiStatus.success;
      return task;
    }
    try {
      final formData = FormData();
      for (final file in imageFiles) {
        formData.files.add(MapEntry(
          'bill_file',
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split(RegExp(r'[/\\]')).last,
          ),
        ));
      }

      final url = ApiRoutes.salesmanExpensesUploadImagesRoute;
      final cancelToken = CancelToken();
      cancelTokens[url] = cancelToken;

      final response = await dio.post<dynamic>(
        url,
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        cancelToken: cancelToken,
      );

      cancelTokens.remove(url);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is List) {
          task.data =
              (data).map((e) => e is String ? e : e.toString()).toList();
        } else if (data is Map<String, dynamic>) {
          final urls = data['urls'] ?? data['images'] ?? data['paths'];
          if (urls is List) {
            task.data = urls.map((e) => e.toString()).toList();
          } else {
            task.data = [];
          }
        } else {
          task.data = [];
        }
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = (response.data is Map<String, dynamic>)
            ? (response.data['message'] ?? response.data['error'] ?? '')
                .toString()
            : '';
        task.status = ApiStatus.fail;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        task.status = ApiStatus.unauthorized;
        task.errorMessage = 'Unauthorized';
        return task;
      }
      task.errorMessage = e.response?.data is Map
          ? (e.response?.data['message'] ?? e.response?.data['error'] ?? '')
              .toString()
          : e.toString();
      task.status = ApiStatus.fail;
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }
}
