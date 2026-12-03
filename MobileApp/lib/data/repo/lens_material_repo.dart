import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/lens_material_api_service.dart';
import '../models/lens_material_model.dart';

class LensMaterialRepo {
  final SharedPrefService sharedPrefService;
  final LensMaterialApiService lensMaterialApiService;
  LensMaterialRepo({
    required this.sharedPrefService,
    required this.lensMaterialApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<LensMaterialModel> _lensMaterials = [];
  List<LensMaterialModel> get lensMaterials => _lensMaterials;

  Future<List<LensMaterialModel>> getLensMaterials() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _lensMaterials;
    }
    final response = await lensMaterialApiService.getLensMaterials(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _lensMaterials = response.data!;
      return _lensMaterials;
    } else {
      _errorMessage = response.errorMessage;
      return _lensMaterials;
    }
  }
}
