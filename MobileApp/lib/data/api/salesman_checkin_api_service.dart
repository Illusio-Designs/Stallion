import '../../constants/api_routes.dart';
import '../models/salesman_checkins.dart';
import 'api_service.dart';
import 'api_task.dart';

class SalesmanCheckinApiService extends ApiService {
  Future<ApiTask<List<SalesmanCheckInModel>>> getCheckinsBySalesmanId({
    required String accessToken,
    required String salesmanId,
  }) async {
    ApiTask<List<SalesmanCheckInModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.salesmanCheckinsBySalesmanIdRoute(salesmanId),
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map(
              (e) => SalesmanCheckInModel.fromJson(e as Map<String, dynamic>),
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

  Future<ApiTask<SalesmanCheckInModel>> createSalesmanCheckin({
    required String accessToken,
    required String salesmanId,
    required DateTime checkInDate,
    required String partyId,
    required String contactPerson,
    required SalesmanCheckInType type,
    String? orderId,
    required DateTime inTime,
    required DateTime outTime,
    required DateTime nextVisitDate,
    double? latitude,
    double? longitude,
    String? checkInRemarks,
  }) async {
    ApiTask<SalesmanCheckInModel> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{
        'salesman_id': salesmanId,
        'check_in_date': checkInDate.toIso8601String(),
        'party_id': partyId,
        'contact_person': contactPerson,
        'type': type == SalesmanCheckInType.visit ? 'visit' : 'ordered',
        'in_time': inTime.toIso8601String(),
        'out_time': outTime.toIso8601String(),
        'next_visit_date': nextVisitDate.toIso8601String(),
      };
      if (type == SalesmanCheckInType.ordered && orderId != null) {
        body['order_id'] = orderId;
      }
      if (latitude != null) {
        body['latitude'] = latitude;
      }
      if (longitude != null) {
        body['longitude'] = longitude;
      }
      if (checkInRemarks != null && checkInRemarks.isNotEmpty) {
        body['check_in_remarks'] = checkInRemarks;
      }

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.salesmanCheckinsRoute,
        ApiRequestType.post,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = SalesmanCheckInModel.fromJson(response.data!);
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

  Future<ApiTask<SalesmanCheckInModel>> updateSalesmanCheckin({
    required String accessToken,
    required String checkinId,
    String? salesmanId,
    DateTime? checkInDate,
    String? partyId,
    String? contactPerson,
    SalesmanCheckInType? type,
    String? orderId,
    DateTime? inTime,
    DateTime? outTime,
    DateTime? nextVisitDate,
    double? latitude,
    double? longitude,
    String? checkInRemarks,
  }) async {
    ApiTask<SalesmanCheckInModel> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{};
      if (salesmanId != null && salesmanId.isNotEmpty) {
        body['salesman_id'] = salesmanId;
      }
      if (checkInDate != null) {
        body['check_in_date'] = checkInDate.toIso8601String();
      }
      if (partyId != null && partyId.isNotEmpty) {
        body['party_id'] = partyId;
      }
      if (contactPerson != null && contactPerson.isNotEmpty) {
        body['contact_person'] = contactPerson;
      }
      if (type != null) {
        body['type'] = type == SalesmanCheckInType.visit ? 'visit' : 'ordered';
      }
      if (orderId != null) {
        body['order_id'] = orderId;
      }
      if (inTime != null) {
        body['in_time'] = inTime.toIso8601String();
      }
      if (outTime != null) {
        body['out_time'] = outTime.toIso8601String();
      }
      if (nextVisitDate != null) {
        body['next_visit_date'] = nextVisitDate.toIso8601String();
      }
      if (latitude != null) {
        body['latitude'] = latitude;
      }
      if (longitude != null) {
        body['longitude'] = longitude;
      }
      if (checkInRemarks != null && checkInRemarks.isNotEmpty) {
        body['check_in_remarks'] = checkInRemarks;
      }

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.salesmanCheckinByIdRoute(checkinId),
        ApiRequestType.put,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = SalesmanCheckInModel.fromJson(response.data!);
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

  Future<ApiTask<void>> deleteSalesmanCheckin({
    required String accessToken,
    required String checkinId,
  }) async {
    ApiTask<void> task = ApiTask.empty();
    try {
      final response = await sendReq<void>(
        ApiRoutes.salesmanCheckinByIdRoute(checkinId),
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
