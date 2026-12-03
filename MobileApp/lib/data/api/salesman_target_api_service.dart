import '../../constants/api_routes.dart';
import '../models/salesman_target.dart';
import 'api_service.dart';
import 'api_task.dart';

class SalesmanTargetApiService extends ApiService {
  Future<ApiTask<List<SalesmanTargetModel>>> getAllTargets({
    required String accessToken,
  }) async {
    ApiTask<List<SalesmanTargetModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.salesmanTargetsRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map(
              (e) => SalesmanTargetModel.fromJson(
                e as Map<String, dynamic>,
              ),
            )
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

  Future<ApiTask<List<SalesmanTargetModel>>> getTargetsBySalesmanId({
    required String accessToken,
    required String salesmanId,
  }) async {
    ApiTask<List<SalesmanTargetModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.salesmanTargetsBySalesmanIdRoute(salesmanId),
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map(
              (e) => SalesmanTargetModel.fromJson(
                e as Map<String, dynamic>,
              ),
            )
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

  Future<ApiTask<SalesmanTargetModel>> createSalesmanTarget({
    required String accessToken,
    required String salesmanId,
    required double targetAmount,
    required DateTime startDate,
    required DateTime endDate,
    String? targetDescription,
    String? targetRemarks,
  }) async {
    ApiTask<SalesmanTargetModel> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{
        'salesman_id': salesmanId,
        'target_amount': targetAmount,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
      };
      if (targetDescription != null && targetDescription.isNotEmpty) {
        body['target_description'] = targetDescription;
      }
      if (targetRemarks != null && targetRemarks.isNotEmpty) {
        body['target_remarks'] = targetRemarks;
      }

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.salesmanTargetsRoute,
        ApiRequestType.post,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = SalesmanTargetModel.fromJson(response.data!);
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

  Future<ApiTask<SalesmanTargetModel>> updateSalesmanTarget({
    required String accessToken,
    required String targetId,
    double? targetAmount,
    DateTime? startDate,
    DateTime? endDate,
    String? orderType, // party_order / distributor_order / ...
    String? targetDescription,
    String? targetRemarks,
  }) async {
    ApiTask<SalesmanTargetModel> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{};
      if (targetAmount != null) {
        body['target_amount'] = targetAmount;
      }
      if (startDate != null) {
        body['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        body['end_date'] = endDate.toIso8601String();
      }
      if (orderType != null && orderType.isNotEmpty) {
        body['order_type'] = orderType;
      }
      if (targetDescription != null && targetDescription.isNotEmpty) {
        body['target_description'] = targetDescription;
      }
      if (targetRemarks != null && targetRemarks.isNotEmpty) {
        body['target_remarks'] = targetRemarks;
      }

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.salesmanTargetByIdRoute(targetId),
        ApiRequestType.put,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = SalesmanTargetModel.fromJson(response.data!);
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

  Future<ApiTask<void>> deleteSalesmanTarget({
    required String accessToken,
    required String targetId,
  }) async {
    ApiTask<void> task = ApiTask.empty();
    try {
      final response = await sendReq<void>(
        ApiRoutes.salesmanTargetByIdRoute(targetId),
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
}
