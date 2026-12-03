import '../../constants/api_routes.dart';
import '../../utils/api_response_parser.dart';
import '../models/paginated_response.dart';
import '../models/party_model.dart';
import 'api_service.dart';
import 'api_task.dart';

class PartiesApiService extends ApiService {
  Future<ApiTask<PartyModel?>> getParties({required String accessToken}) async {
    ApiTask<PartyModel?> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.partiesRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success) {
        if (response.data != null) {
          task.data = PartyModel.fromJson(response.data!);
        }
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<PaginatedResponse<PartyModel>>> getMyParties({
    required String accessToken,
    int page = 1,
    int limit = 100,
    String? search,
  }) async {
    ApiTask<PaginatedResponse<PartyModel>> task = ApiTask.empty();
    try {
      final query = StringBuffer('page=$page&limit=$limit');
      if (search != null && search.isNotEmpty) {
        query.write('&search=${Uri.encodeQueryComponent(search)}');
      }
      final response = await sendReq<Map<String, dynamic>>(
        '${ApiRoutes.partiesRoute}/my?$query',
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = parsePaginatedList(response.data, PartyModel.fromJson);
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<List<PartyModel>>> getSalesmanParties({
    required String accessToken,
    required String salesmanId,
  }) async {
    ApiTask<List<PartyModel>> task = ApiTask.empty();
    try {
      final response = await sendReq<List<dynamic>>(
        ApiRoutes.getSalesmanParties(salesmanId),
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = response.data!
            .map((e) => PartyModel.fromJson(e as Map<String, dynamic>))
            .toList();
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<PartyModel>> createParty({
    required String accessToken,
    required PartyModel party,
  }) async {
    ApiTask<PartyModel> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.partiesRoute,
        ApiRequestType.post,
        party.toJson(),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = PartyModel.fromJson(response.data!);
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<bool>> updateParty({
    required String accessToken,
    required PartyModel party,
  }) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final body = party.toJson();

      final response = await sendReq<Map<String, dynamic>>(
        '${ApiRoutes.partiesRoute}/${party.partyId}',
        ApiRequestType.put,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );

      if (response.status == ApiStatus.success && response.data != null) {
        task.data = true;
        task.status = ApiStatus.success;
      } else {
        task.data = false;
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.data = false;
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  /// DELETE returns `{ message }` only — not a party payload.
  Future<ApiTask<bool>> deleteParty({
    required String accessToken,
    required String partyId,
  }) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        '${ApiRoutes.partiesRoute}/$partyId',
        ApiRequestType.delete,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      if (response.status == ApiStatus.success) {
        task.data = true;
        task.status = ApiStatus.success;
      } else {
        task.data = false;
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.data = false;
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<bool>> verifyPartyLocation({
    required String accessToken,
    required String partyId,
    required double latitude,
    required double longitude,
    double? accuracy,
  }) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
      };
      if (accuracy != null) body['accuracy'] = accuracy;

      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.partyVerifyLocationRoute(partyId),
        ApiRequestType.put,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );

      if (response.status == ApiStatus.success) {
        task.data = true;
        task.status = ApiStatus.success;
      } else {
        task.data = false;
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.data = false;
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }
}
