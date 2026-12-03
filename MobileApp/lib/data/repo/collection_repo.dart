import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/collection_api_service.dart';
import '../models/collection_model.dart';

class CollectionRepo {
  final SharedPrefService sharedPrefService;
  final CollectionApiService collectionApiService;
  CollectionRepo({
    required this.sharedPrefService,
    required this.collectionApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<CollectionModel> _collections = [];
  List<CollectionModel> get collections => _collections;

  Future<List<CollectionModel>> getCollections() async {
    final response = await collectionApiService.getCollections();
    if (response.status == ApiStatus.success && response.data != null) {
      _collections = response.data!;
      return _collections;
    } else {
      _errorMessage = response.errorMessage;
      return _collections;
    }
  }
}
