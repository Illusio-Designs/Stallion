import '../../constants/api_routes.dart';
import '../../utils/api_response_parser.dart';
import '../models/cities_model.dart';
import '../models/paginated_response.dart';
import 'api_service.dart';
import 'api_task.dart';

class CityApiService extends ApiService {
  Future<ApiTask<PaginatedResponse<CitiesModel>>> getCities({
    required String accessToken,
    required String stateId,
    int page = 1,
    int limit = 500,
  }) async {
    ApiTask<PaginatedResponse<CitiesModel>> task = ApiTask.empty();
    try {
      final url = '${ApiRoutes.cityRoute}/get?page=$page&limit=$limit';
      final response = await sendReq<Map<String, dynamic>>(
        url,
        ApiRequestType.post,
        {'state_id': stateId},
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = parsePaginatedList(response.data, CitiesModel.fromJson);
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
