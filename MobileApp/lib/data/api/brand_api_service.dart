import '../../constants/api_routes.dart';
import '../models/brand_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class BrandApiService extends ApiService {
  Future<ApiTask<List<BrandModel>>> getBrands({
    required String accessToken,
  }) async {
    ApiTask<List<BrandModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.brandRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data
            ?.map((e) => BrandModel.fromJson(e as Map<String, dynamic>))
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
