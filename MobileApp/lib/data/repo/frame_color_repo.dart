import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/frame_color_api_service.dart';
import '../models/frame_color_model.dart';

class FrameColorRepo {
  final SharedPrefService sharedPrefService;
  final FrameColorApiService frameColorApiService;
  FrameColorRepo({
    required this.sharedPrefService,
    required this.frameColorApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<FrameColorModel> _frameColors = [];
  List<FrameColorModel> get frameColors => _frameColors;

  Future<List<FrameColorModel>> getFrameColors() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _frameColors;
    }
    final response = await frameColorApiService.getFrameColors(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _frameColors = response.data!;
      return _frameColors;
    } else {
      _errorMessage = response.errorMessage;
      return _frameColors;
    }
  }
}
