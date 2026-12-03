import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/offer_api_service.dart';
import '../models/offer_model.dart';
import '../models/order_model.dart';

class OfferRepo {
  final SharedPrefService sharedPrefService;
  final OfferApiService offerApiService;

  OfferRepo({required this.sharedPrefService, required this.offerApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<List<OfferModel>> getAvailableOffers(
    List<OrderItemModel> orderItems,
  ) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return [];
    }
    final response = await offerApiService.getAvailableOffers(
      accessToken: accessToken,
      orderItems: orderItems,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = '';
      return response.data!;
    }
    _errorMessage = response.errorMessage;
    return [];
  }
}
