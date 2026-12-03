import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/state_api_service.dart';
import '../models/state_model.dart';

class StateRepo {
  final SharedPrefService sharedPrefService;
  final StateApiService stateApiService;
  StateRepo({required this.sharedPrefService, required this.stateApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<StateModel> _states = [];
  List<StateModel> get states => _states;

  Future<List<StateModel>> getStates(String countryId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _states;
    }
    final response = await stateApiService.getStates(
      accessToken: accessToken,
      countryId: countryId,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _states = response.data!;
      return _states;
    } else {
      _errorMessage = response.errorMessage;
      return _states;
    }
  }
}
