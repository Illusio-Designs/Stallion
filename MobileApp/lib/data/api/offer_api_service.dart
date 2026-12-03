import '../../constants/api_routes.dart';
import '../models/offer_model.dart';
import '../models/order_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class OfferApiService extends ApiService {
  /// Returns offers that discount [orderItems] (priced off WHP server-side).
  Future<ApiTask<List<OfferModel>>> getAvailableOffers({
    required String accessToken,
    required List<OrderItemModel> orderItems,
  }) async {
    ApiTask<List<OfferModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.offersAvailableRoute,
        ApiRequestType.post,
        {
          'order_items': orderItems
              .map((e) => {'product_id': e.productId, 'quantity': e.quantity})
              .toList(),
        },
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map((e) => OfferModel.fromJson(e as Map<String, dynamic>))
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
