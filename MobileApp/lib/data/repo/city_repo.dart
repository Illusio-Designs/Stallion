import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/city_api_service.dart';
import '../models/cities_model.dart';

class CityRepo {
  final SharedPrefService sharedPrefService;
  final CityApiService cityApiService;
  CityRepo({required this.sharedPrefService, required this.cityApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<CitiesModel> _cities = [];
  List<CitiesModel> get cities => _cities;

  Future<List<CitiesModel>> getCities(String stateId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _cities;
    }
    final response = await cityApiService.getCities(
      accessToken: accessToken,
      stateId: stateId,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _cities = response.data!.data;
      return _cities;
    } else {
      _errorMessage = response.errorMessage;
      return _cities;
    }
  }
}
