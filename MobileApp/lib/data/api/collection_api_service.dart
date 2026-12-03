import '../../constants/api_routes.dart';
import '../models/collection_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class CollectionApiService extends ApiService {
  Future<ApiTask<List<CollectionModel>>> getCollections() async {
    ApiTask<List<CollectionModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.collectionRoute,
        ApiRequestType.get,
        null,
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data
            ?.map((e) => CollectionModel.fromJson(e as Map<String, dynamic>))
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
