import '../../constants/api_routes.dart';
import '../models/shape_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class ShapesApiService extends ApiService {
  Future<ApiTask<List<ShapeModel>>> getShapes({
    required String accessToken,
  }) async {
    ApiTask<List<ShapeModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.shapesRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data
            ?.map((e) => ShapeModel.fromJson(e as Map<String, dynamic>))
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
