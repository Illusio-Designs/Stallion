import '../../constants/api_routes.dart';
import '../models/state_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class StateApiService extends ApiService {
  Future<ApiTask<List<StateModel>>> getStates({
    required String accessToken,
    required String countryId,
  }) async {
    ApiTask<List<StateModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        '${ApiRoutes.stateRoute}/get',
        ApiRequestType.post,
        {'country_id': countryId},
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data
            ?.map((e) => StateModel.fromJson(e as Map<String, dynamic>))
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
