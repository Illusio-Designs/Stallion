import '../../constants/api_routes.dart';
import '../models/zone_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class ZoneApiService extends ApiService {
  Future<ApiTask<List<ZoneModel>>> getZones({
    required String accessToken,
    required String cityId,
  }) async {
    ApiTask<List<ZoneModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        '${ApiRoutes.zoneRoute}/get',
        ApiRequestType.post,
        {'city_id': cityId},
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data
            ?.map((e) => ZoneModel.fromJson(e as Map<String, dynamic>))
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
