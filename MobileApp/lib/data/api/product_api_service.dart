import '../../constants/api_routes.dart';
import '../../utils/api_response_parser.dart';
import '../models/paginated_response.dart';
import '../models/product_filter_model.dart';
import '../models/product_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class ProductApiService extends ApiService {
  Future<ApiTask<PaginatedResponse<ProductModel>>> getProducts({
    required String accessToken,
    required int page,
    required int limit,
    required ProductFilterModel productFilterModel,
  }) async {
    ApiTask<PaginatedResponse<ProductModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        '${ApiRoutes.productsRoute}?page=$page&limit=$limit',
        ApiRequestType.post,
        productFilterModel.toJson(),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = parsePaginatedList(response.data, ProductModel.fromJson);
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

  Future<ApiTask<List<ProductModel>>> getFeaturedProducts({
    required String collectionId,
  }) async {
    ApiTask<List<ProductModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.featuredProductsRoute,
        ApiRequestType.post,
        {'collection_id': collectionId},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data
            ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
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
