import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/countries_api_service.dart';
import '../models/country_model.dart';

class CountryRepo {
  final SharedPrefService sharedPrefService;
  final CountriesApiService countriesApiService;
  CountryRepo({
    required this.sharedPrefService,
    required this.countriesApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<CountryModel> _countries = [];
  List<CountryModel> get countries => _countries;

  Future<List<CountryModel>> getCountries() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _countries;
    }
    final response = await countriesApiService.getCountries(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _countries = response.data!;
      return _countries;
    } else {
      _errorMessage = response.errorMessage;
      return _countries;
    }
  }
}
