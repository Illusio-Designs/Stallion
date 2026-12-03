import '../../domain/services/shared_pref_service.dart';
import '../../utils/logger.dart';
import '../api/api_task.dart';
import '../api/order_api_service.dart';
import '../models/order_model.dart';
import '../models/order_quote_model.dart';
import '../models/pagination_model.dart';

class OrderRepo {
  final SharedPrefService sharedPrefService;
  final OrderApiService orderApiService;
  OrderRepo({required this.sharedPrefService, required this.orderApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  PaginationModel? _pagination;
  PaginationModel? get pagination => _pagination;

  bool get hasMore => _pagination?.hasMore ?? false;

  static const int defaultLimit = 50;

  Future<List<OrderModel>> getOrders({
    int page = 1,
    int limit = defaultLimit,
    bool append = false,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return [];
    }
    final response = await orderApiService.getOrders(
      accessToken: accessToken,
      page: page,
      limit: limit,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      final paginated = response.data!;
      if (append && page > 1) {
        _orders = [..._orders, ...paginated.data];
      } else {
        _orders = paginated.data;
      }
      _pagination = paginated.pagination;
      return _orders;
    } else {
      _errorMessage = response.errorMessage;
      logger.d('Order fetch error: $_errorMessage');
      return _orders;
    }
  }

  Future<OrderModel?> createOrder({
    required OrderModel order,
    required String zoneId,
    String? offerId,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await orderApiService.createOrder(
      order: order,
      accessToken: accessToken,
      zoneId: zoneId,
      offerId: offerId,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return response.data!;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<OrderQuoteModel?> quoteOrder({
    required List<OrderItemModel> orderItems,
    String? offerId,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await orderApiService.quoteOrder(
      accessToken: accessToken,
      orderItems: orderItems,
      offerId: offerId,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = '';
      return response.data!;
    }
    _errorMessage = response.errorMessage;
    return null;
  }
}
