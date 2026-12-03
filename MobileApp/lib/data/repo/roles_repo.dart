import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/roles_api_service.dart';
import '../models/role_model.dart';

class RolesRepo {
  final SharedPrefService sharedPrefService;
  final RolesApiService rolesApiService;
  RolesRepo({required this.sharedPrefService, required this.rolesApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<RoleModel> _roles = [];
  List<RoleModel> get roles => _roles;

  Future<List<RoleModel>> getRoles() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _roles;
    }
    final response = await rolesApiService.getRoles(accessToken: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      _roles = response.data!;
      return _roles;
    } else {
      _errorMessage = response.errorMessage;
      return _roles;
    }
  }
}
