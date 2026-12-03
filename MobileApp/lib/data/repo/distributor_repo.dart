import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/distributor_api_service.dart';
import '../models/distributor_model.dart';
import '../models/party_model.dart';

class DistributorRepo {
  final SharedPrefService sharedPrefService;
  final DistributorApiService distributorApiService;
  DistributorRepo({
    required this.sharedPrefService,
    required this.distributorApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  DistributorModel? _distributor;
  DistributorModel? get distributor => _distributor;

  List<PartyModel> _parties = [];
  List<PartyModel> get parties => _parties;

  Future<DistributorModel?> getDistributors() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await distributorApiService.getDistributors(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _distributor = response.data!;
      return _distributor;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<List<PartyModel>> getParties() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _parties;
    }
    final response = await distributorApiService.getParties(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _parties = response.data!;
      return _parties;
    } else {
      _errorMessage = response.errorMessage;
      return _parties;
    }
  }
}
