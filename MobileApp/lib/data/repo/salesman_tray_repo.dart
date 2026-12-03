import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/salesman_tray_api_service.dart';
import '../models/salesman_tray_with_details_model.dart';

class SalesmanTrayRepo {
  final SharedPrefService sharedPrefService;
  final SalesmanTrayApiService salesmanTrayApiService;
  SalesmanTrayRepo({
    required this.sharedPrefService,
    required this.salesmanTrayApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  SalesmanTrayWithDetailsModel? _salesmanTray;
  SalesmanTrayWithDetailsModel? get salesmanTray => _salesmanTray;

  Future<SalesmanTrayWithDetailsModel?> getSalesmanTray(String salesmanId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _salesmanTray;
    }
    final response = await salesmanTrayApiService.getSalesmanTrays(
      salesmanId: salesmanId,
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success &&
        response.data != null &&
        response.data!.isNotEmpty) {
      _salesmanTray = response.data!.first;
      return _salesmanTray;
    } else {
      _errorMessage = response.errorMessage;
      _salesmanTray = null;
      return null;
    }
  }
}
