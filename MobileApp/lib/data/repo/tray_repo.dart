import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/trays_api_service.dart';
import '../models/tray_product_model.dart';

class TrayRepo {
  final SharedPrefService sharedPrefService;
  final TraysApiService traysApiService;
  TrayRepo({required this.sharedPrefService, required this.traysApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<TrayProductModel> _trayProducts = [];
  List<TrayProductModel> get trayProducts => _trayProducts;

  Future<List<TrayProductModel>> getTrayProducts(String trayId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _trayProducts;
    }
    final response = await traysApiService.getTrayProducts(
      trayId: trayId,
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _trayProducts = response.data!;
      return _trayProducts;
    } else {
      _errorMessage = response.errorMessage;
      return _trayProducts;
    }
  }
}
