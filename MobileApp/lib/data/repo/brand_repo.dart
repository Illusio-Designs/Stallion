import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/brand_api_service.dart';
import '../models/brand_model.dart';

class BrandRepo {
  final SharedPrefService sharedPrefService;
  final BrandApiService brandApiService;
  BrandRepo({required this.sharedPrefService, required this.brandApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<BrandModel> _brands = [];
  List<BrandModel> get brands => _brands;

  Future<List<BrandModel>> getBrands() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _brands;
    }
    final response = await brandApiService.getBrands(accessToken: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      _brands = response.data!;
      return _brands;
    } else {
      _errorMessage = response.errorMessage;
      return _brands;
    }
  }
}
