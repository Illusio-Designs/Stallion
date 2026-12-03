import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/lens_color_api_service.dart';
import '../models/lens_color_model.dart';

class LensColorRepo {
  final SharedPrefService sharedPrefService;
  final LensColorApiService lensColorApiService;
  LensColorRepo({
    required this.sharedPrefService,
    required this.lensColorApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<LensColorModel> _lensColors = [];
  List<LensColorModel> get lensColors => _lensColors;

  Future<List<LensColorModel>> getLensColors() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _lensColors;
    }
    final response = await lensColorApiService.getLensColors(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _lensColors = response.data!;
      return _lensColors;
    } else {
      _errorMessage = response.errorMessage;
      return _lensColors;
    }
  }
}
