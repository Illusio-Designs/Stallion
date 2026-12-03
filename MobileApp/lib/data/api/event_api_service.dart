import '../../constants/api_routes.dart';
import '../models/event_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class EventApiService extends ApiService {
  Future<ApiTask<List<EventModel>>> getEvents({
    required String accessToken,
  }) async {
    ApiTask<List<EventModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.eventRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data
            ?.map((e) => EventModel.fromJson(e as Map<String, dynamic>))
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
