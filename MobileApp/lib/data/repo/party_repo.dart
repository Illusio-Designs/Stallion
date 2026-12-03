import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/parties_api_service.dart';
import '../models/party_model.dart';

class PartyRepo {
  final SharedPrefService sharedPrefService;
  final PartiesApiService partyApiService;
  PartyRepo({required this.sharedPrefService, required this.partyApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  PartyModel? _party;
  PartyModel? get party => _party;

  List<PartyModel> _parties = [];
  List<PartyModel> get parties => _parties;

  Future<PartyModel?> getParty() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await partyApiService.getParties(accessToken: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      _party = response.data!;
      return _party;
    } else {
      _errorMessage = response.errorMessage;
      return _party;
    }
  }

  Future<List<PartyModel>> getMyParties({
    int page = 1,
    int limit = 100,
    String? search,
    bool append = false,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _parties;
    }
    final response = await partyApiService.getMyParties(
      accessToken: accessToken,
      page: page,
      limit: limit,
      search: search,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      final paginated = response.data!;
      if (append && page > 1) {
        _parties = [..._parties, ...paginated.data];
      } else {
        _parties = paginated.data;
      }
      return _parties;
    } else {
      _errorMessage = response.errorMessage;
      return _parties;
    }
  }

  Future<bool> createParty(PartyModel party) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await partyApiService.createParty(
      accessToken: accessToken,
      party: party,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  Future<bool> updateParty(PartyModel party) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }

    final response = await partyApiService.updateParty(
      accessToken: accessToken,
      party: party,
    );

    if (response.status == ApiStatus.success && response.data == true) {
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  Future<List<PartyModel>> getSalesmanParties(String salesmanId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return [];
    }
    final response = await partyApiService.getSalesmanParties(
      accessToken: accessToken,
      salesmanId: salesmanId,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return response.data!;
    } else {
      _errorMessage = response.errorMessage;
      return [];
    }
  }

  Future<bool> deleteParty(String partyId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await partyApiService.deleteParty(
      accessToken: accessToken,
      partyId: partyId,
    );
    if (response.status == ApiStatus.success) {
      _parties = _parties.where((p) => p.partyId != partyId).toList();
      return true;
    }
    _errorMessage = response.errorMessage;
    return false;
  }

  Future<bool> verifyPartyLocation({
    required String partyId,
    required double latitude,
    required double longitude,
    double? accuracy,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await partyApiService.verifyPartyLocation(
      accessToken: accessToken,
      partyId: partyId,
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
    );
    if (response.status == ApiStatus.success && response.data == true) {
      _errorMessage = '';
      return true;
    }
    _errorMessage = response.errorMessage;
    return false;
  }
}
