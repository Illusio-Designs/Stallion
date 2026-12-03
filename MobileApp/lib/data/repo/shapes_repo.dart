import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/shapes_api_service.dart';
import '../models/shape_model.dart';

class ShapesRepo {
  final SharedPrefService sharedPrefService;
  final ShapesApiService shapesApiService;
  ShapesRepo({required this.sharedPrefService, required this.shapesApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<ShapeModel> _shapes = [];
  List<ShapeModel> get shapes => _shapes;

  Future<List<ShapeModel>> getShapes() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _shapes;
    }
    final response = await shapesApiService.getShapes(accessToken: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      _shapes = response.data!;
      return _shapes;
    } else {
      _errorMessage = response.errorMessage;
      return _shapes;
    }
  }
}
