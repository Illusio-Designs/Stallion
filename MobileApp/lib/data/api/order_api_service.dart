import '../../constants/api_routes.dart';
import '../../utils/api_response_parser.dart';
import '../models/order_model.dart';
import '../models/order_quote_model.dart';
import '../models/paginated_response.dart';
import 'api_service.dart';
import 'api_task.dart';

class OrderApiService extends ApiService {
  Future<ApiTask<PaginatedResponse<OrderModel>>> getOrders({
    required String accessToken,
    int page = 1,
    int limit = 50,
  }) async {
    ApiTask<PaginatedResponse<OrderModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        '${ApiRoutes.myOrdersRoute}?page=$page&limit=$limit',
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = parsePaginatedList(response.data, OrderModel.fromJson);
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

  Future<ApiTask<OrderModel>> createOrder({
    required OrderModel order,
    required String accessToken,
    String? zoneId,
    String? offerId,
  }) async {
    ApiTask<OrderModel> task = ApiTask.empty();
    try {
      final body = order.toJson();
      if (zoneId != null) {
        body['zone_id'] = zoneId;
      }
      final resolvedOfferId = offerId ?? order.offerId;
      if (resolvedOfferId != null && resolvedOfferId.isNotEmpty) {
        body['offer_id'] = resolvedOfferId;
      }
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.orderRoute,
        ApiRequestType.post,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = OrderModel.fromJson(response.data!);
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

  /// Price preview for a cart. Does not create an order or touch stock.
  Future<ApiTask<OrderQuoteModel>> quoteOrder({
    required String accessToken,
    required List<OrderItemModel> orderItems,
    String? offerId,
  }) async {
    ApiTask<OrderQuoteModel> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{
        'order_items': orderItems
            .map((e) => {'product_id': e.productId, 'quantity': e.quantity})
            .toList(),
      };
      if (offerId != null && offerId.isNotEmpty) {
        body['offer_id'] = offerId;
      }
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.orderQuoteRoute,
        ApiRequestType.post,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = OrderQuoteModel.fromJson(response.data!);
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
