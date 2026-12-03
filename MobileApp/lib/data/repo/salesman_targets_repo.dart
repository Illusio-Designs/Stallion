import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/salesman_target_api_service.dart';
import '../models/salesman_target.dart';

class SalesmanTargetsRepo {
  final SharedPrefService sharedPrefService;
  final SalesmanTargetApiService salesmanTargetApiService;
  SalesmanTargetsRepo({
    required this.sharedPrefService,
    required this.salesmanTargetApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<List<SalesmanTargetModel>> getAllTargets() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return [];
    }
    final response = await salesmanTargetApiService.getAllTargets(
      accessToken: accessToken,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return response.data!;
    } else {
      _errorMessage = response.errorMessage;
      return [];
    }
  }

  Future<List<SalesmanTargetModel>> getTargetsBySalesmanId(
    String salesmanId,
  ) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return [];
    }
    final response = await salesmanTargetApiService.getTargetsBySalesmanId(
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

  Future<SalesmanTargetModel?> createTarget({
    required SalesmanTargetModel target,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await salesmanTargetApiService.createSalesmanTarget(
      accessToken: accessToken,
      salesmanId: target.salesmanId,
      targetAmount: target.targetAmount,
      startDate: target.startDate,
      endDate: target.endDate,
      targetDescription: target.targetDescription,
      targetRemarks: target.targetRemarks,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return response.data!;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<SalesmanTargetModel?> updateTarget({
    required SalesmanTargetModel target,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await salesmanTargetApiService.updateSalesmanTarget(
      accessToken: accessToken,
      targetId: target.id,
      targetAmount: target.targetAmount,
      startDate: target.startDate,
      endDate: target.endDate,
      targetDescription: target.targetDescription,
      targetRemarks: target.targetRemarks,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      return response.data!;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<bool> deleteTarget({required String targetId}) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return false;
    }
    final response = await salesmanTargetApiService.deleteSalesmanTarget(
      accessToken: accessToken,
      targetId: targetId,
    );
    if (response.status == ApiStatus.success) {
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }
}
