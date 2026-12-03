import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/event_api_service.dart';
import '../models/event_model.dart';

class EventRepo {
  final SharedPrefService sharedPrefService;
  final EventApiService eventApiService;
  EventRepo({required this.sharedPrefService, required this.eventApiService});

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<EventModel> _events = [];
  List<EventModel> get events => _events;

  Future<List<EventModel>> getEvents() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _events;
    }
    final response = await eventApiService.getEvents(accessToken: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      _events = response.data!;
      return _events;
    } else {
      _errorMessage = response.errorMessage;
      return _events;
    }
  }
}
