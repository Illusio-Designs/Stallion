import '../../constants/api_routes.dart';
import '../models/salesman_tray_with_details_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class SalesmanTrayApiService extends ApiService {
  Future<ApiTask<List<SalesmanTrayWithDetailsModel>>> getSalesmanTrays({
    required String salesmanId,
    required String accessToken,
  }) async {
    ApiTask<List<SalesmanTrayWithDetailsModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.salesmanTraysRoute,
        ApiRequestType.post,
        {'salesman_id': salesmanId},
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map((e) => SalesmanTrayWithDetailsModel.fromJson(
                e as Map<String, dynamic>))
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
}
