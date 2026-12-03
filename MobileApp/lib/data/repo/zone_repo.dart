import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/zone_api_service.dart';
import '../models/zone_model.dart';

class ZoneRepo {
  final SharedPrefService sharedPrefService;
  final ZoneApiService zoneApiService;
  ZoneRepo({required this.sharedPrefService, required this.zoneApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<ZoneModel> _zones = [];
  List<ZoneModel> get zones => _zones;

  Future<List<ZoneModel>> getZones(String cityId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _zones;
    }
    final response = await zoneApiService.getZones(
      accessToken: accessToken,
      cityId: cityId,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _zones = response.data!;
      return _zones;
    } else {
      _errorMessage = response.errorMessage;
      return _zones;
    }
  }
}
