import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/frame_type_api_service.dart';
import '../models/frame_type_model.dart';

class FrameTypeRepo {
  final SharedPrefService sharedPrefService;
  final FrameTypeApiService frameTypeApiService;
  FrameTypeRepo({
    required this.sharedPrefService,
    required this.frameTypeApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<FrameTypeModel> _frameTypes = [];
  List<FrameTypeModel> get frameTypes => _frameTypes;

  Future<List<FrameTypeModel>> getFrameTypes() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _frameTypes;
    }
    final response = await frameTypeApiService.getFrameTypes(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _frameTypes = response.data!;
      return _frameTypes;
    } else {
      _errorMessage = response.errorMessage;
      return _frameTypes;
    }
  }
}
