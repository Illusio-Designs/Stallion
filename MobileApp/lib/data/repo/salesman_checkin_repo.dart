import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/salesman_checkin_api_service.dart';
import '../models/salesman_checkins.dart';

class SalesmanCheckinRepo {
  final SharedPrefService sharedPrefService;
  final SalesmanCheckinApiService salesmanCheckinApiService;

  SalesmanCheckinRepo({
    required this.sharedPrefService,
    required this.salesmanCheckinApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  String? _salesmanId;
  List<SalesmanCheckInModel> _checkins = [];
  List<SalesmanCheckInModel> get checkins => _checkins;

  Future<List<SalesmanCheckInModel>> getCheckins(String salesmanId) async {
    _salesmanId = salesmanId;
    _errorMessage = '';
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return [];
    }
    final response = await salesmanCheckinApiService.getCheckinsBySalesmanId(
      accessToken: accessToken,
      salesmanId: salesmanId,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _checkins = response.data!;
      _errorMessage = '';
      return _checkins;
    } else {
      _errorMessage = response.errorMessage.isNotEmpty
          ? response.errorMessage
          : 'Failed to load check-ins';
      return [];
    }
  }

  Future<SalesmanCheckInModel?> createCheckin(
    SalesmanCheckInModel checkin,
  ) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await salesmanCheckinApiService.createSalesmanCheckin(
      accessToken: accessToken,
      salesmanId: checkin.salesmanId,
      checkInDate: checkin.checkInDate,
      partyId: checkin.partyId,
      contactPerson: checkin.contactPerson,
      type: checkin.type,
      orderId: checkin.orderId,
      inTime: checkin.inTime,
      outTime: checkin.outTime,
      nextVisitDate: checkin.nextVisitDate,
      latitude: checkin.latitude,
      longitude: checkin.longitude,
      checkInRemarks: checkin.checkInRemarks,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return response.data!;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<SalesmanCheckInModel?> updateCheckin(
    SalesmanCheckInModel checkin,
  ) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await salesmanCheckinApiService.updateSalesmanCheckin(
      accessToken: accessToken,
      checkinId: checkin.id,
      salesmanId: checkin.salesmanId,
      checkInDate: checkin.checkInDate,
      partyId: checkin.partyId,
      contactPerson: checkin.contactPerson,
      type: checkin.type,
      orderId: checkin.orderId,
      inTime: checkin.inTime,
      outTime: checkin.outTime,
      nextVisitDate: checkin.nextVisitDate,
      latitude: checkin.latitude,
      longitude: checkin.longitude,
      checkInRemarks: checkin.checkInRemarks,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return response.data!;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<bool> deleteCheckin(String checkinId) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await salesmanCheckinApiService.deleteSalesmanCheckin(
      accessToken: accessToken,
      checkinId: checkinId,
    );
    if (response.status == ApiStatus.success) {
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  Future<void> _reloadCheckins() async {
    if (_salesmanId != null && _salesmanId!.isNotEmpty) {
      await getCheckins(_salesmanId!);
    }
  }

  Future<List<SalesmanCheckInModel>> reloadAfterMutation() async {
    await _reloadCheckins();
    return _checkins;
  }
}
