import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/frame_material_api_service.dart';
import '../models/frame_material_model.dart';

class FrameMaterialRepo {
  final SharedPrefService sharedPrefService;
  final FrameMaterialApiService frameMaterialApiService;
  FrameMaterialRepo({
    required this.sharedPrefService,
    required this.frameMaterialApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<FrameMaterialModel> _frameMaterials = [];
  List<FrameMaterialModel> get frameMaterials => _frameMaterials;

  Future<List<FrameMaterialModel>> getFrameMaterials() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _frameMaterials;
    }
    final response = await frameMaterialApiService.getFrameMaterials(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _frameMaterials = response.data!;
      return _frameMaterials;
    } else {
      _errorMessage = response.errorMessage;
      return _frameMaterials;
    }
  }
}
