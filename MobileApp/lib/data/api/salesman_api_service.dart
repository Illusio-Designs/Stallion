import '../../constants/api_routes.dart';
import '../models/salesman_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class SalesmanApiService extends ApiService {
  Future<ApiTask<SalesmanModel>> getSalesmen({
    required String accessToken,
  }) async {
    ApiTask<SalesmanModel> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.salesmanRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = SalesmanModel.fromJson(response.data!);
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
