import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/color_code_api_service.dart';
import '../models/color_code_model.dart';

class ColorCodesRepo {
  final SharedPrefService sharedPrefService;
  final ColorCodeApiService colorCodeApiService;
  ColorCodesRepo({
    required this.sharedPrefService,
    required this.colorCodeApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<ColorCodeModel> _colorCodes = [];
  List<ColorCodeModel> get colorCodes => _colorCodes;

  Future<List<ColorCodeModel>> getColorCodes() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _colorCodes;
    }
    final response = await colorCodeApiService.getColorCodes(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _colorCodes = response.data!;
      return _colorCodes;
    } else {
      _errorMessage = response.errorMessage;
      return _colorCodes;
    }
  }
}
