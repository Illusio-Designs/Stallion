import '../../constants/api_routes.dart';
import '../models/distributor_model.dart';
import '../models/party_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class DistributorApiService extends ApiService {
  Future<ApiTask<List<PartyModel>>> getParties({
    required String accessToken,
  }) async {
    ApiTask<List<PartyModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.distributorPartiesRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map((e) => PartyModel.fromJson(e as Map<String, dynamic>))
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

  Future<ApiTask<DistributorModel>> getDistributors({
    required String accessToken,
  }) async {
    ApiTask<DistributorModel> task = ApiTask.empty();
    try {
      final url = ApiRoutes.distributorRoute;
      final response = await sendReq<Map<String, dynamic>>(
        url,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = DistributorModel.fromJson(response.data!);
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
