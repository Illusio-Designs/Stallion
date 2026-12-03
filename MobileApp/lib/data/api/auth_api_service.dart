import '../../constants/api_routes.dart';
import '../../utils/logger.dart';
import 'api_service.dart';
import 'api_task.dart';

class AuthApiService extends ApiService {
  Future<ApiTask<bool>> checkUser({required String phoneNumber}) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.checkUserRoute,
        ApiRequestType.post,
        {'phoneNumber': phoneNumber},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = true;
        task.status = ApiStatus.success;
      } else {
        task.errorMessage = response.errorMessage;
        task.httpStatusCode = response.httpStatusCode;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<bool>> sendOtp({required String phoneNumber}) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.sendOtpRoute,
        ApiRequestType.post,
        {'phoneNumber': phoneNumber},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = true;
        task.status = ApiStatus.success;
      } else {
        logger.d('Failed to send OTP: ${response.errorMessage}');
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
      }
    } on Exception catch (e) {
      logger.d('Failed to send OTP: ${e.toString()}');
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<String>> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    ApiTask<String> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.verifyOtpRoute,
        ApiRequestType.post,
        {'phoneNumber': phoneNumber, 'otp': otp},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        final ticket = response.data?['verificationTicket'];
        if (ticket is String && ticket.isNotEmpty) {
          task.data = ticket;
          task.status = ApiStatus.success;
        } else {
          task.errorMessage = 'No verification ticket in OTP response';
          task.status = ApiStatus.fail;
        }
      } else {
        task.errorMessage = response.errorMessage;
        task.httpStatusCode = response.httpStatusCode;
        task.status = response.status;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  /// Verifies the MSG91 OTP widget's JWT access token server-side.
  /// Used in the single-call login flow: widget returns [accessToken] after
  /// the user completes OTP, then call [login] with that token directly.
  Future<ApiTask<String>> verifyToken({
    required String accessToken,
    String? phoneNumber,
  }) async {
    ApiTask<String> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{'accessToken': accessToken};
      if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.verifyTokenRoute,
        ApiRequestType.post,
        body,
      );
      if (response.status == ApiStatus.success && response.data != null) {
        final ticket = response.data?['verificationTicket'];
        if (ticket is String && ticket.isNotEmpty) {
          task.data = ticket;
          task.status = ApiStatus.success;
        } else {
          task.errorMessage = 'No verification ticket in OTP response';
          task.status = ApiStatus.fail;
        }
      } else {
        task.errorMessage = response.errorMessage;
        task.httpStatusCode = response.httpStatusCode;
        task.status = response.status;
      }
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  /// Logs in and returns the token and assigned roles.
  ///
  /// Pass [accessToken] (from the MSG91 OTP widget) to verify OTP and log in
  /// in a single call. For a separate verification request, pass its ticket.
  Future<ApiTask<({String token, String? role, List<String> roles})>> login({
    required String phoneNumber,
    String? accessToken,
    String? verificationTicket,
  }) async {
    final task =
        ApiTask<({String token, String? role, List<String> roles})>.empty();
    try {
      final body = <String, dynamic>{'phoneNumber': phoneNumber};
      if (accessToken != null) body['accessToken'] = accessToken;
      if (verificationTicket != null) {
        body['verificationTicket'] = verificationTicket;
      }
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.loginRoute,
        ApiRequestType.post,
        body,
      );
      if (response.status == ApiStatus.success && response.data != null) {
        final data = response.data!;
        final token = data['token'];
        if (token is! String || token.isEmpty) {
          task.errorMessage = 'No token in login response';
          task.status = ApiStatus.fail;
          return task;
        }
        final role = data['role'] is String ? data['role'] as String : null;
        final roles = data['roles'];
        task.data = (
          token: token,
          role: role,
          roles: roles is List
              ? roles.whereType<String>().toList()
              : [if (role != null) role],
        );
        task.status = ApiStatus.success;
      } else {
        task.data = null;
        task.errorMessage = response.errorMessage;
        task.httpStatusCode = response.httpStatusCode;
        task.status = response.status;
      }
      return task;
    } on Exception catch (e) {
      task.errorMessage = e.toString();
      task.status = ApiStatus.fail;
    }
    return task;
  }

  Future<ApiTask<bool>> checkToken({required String accessToken}) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.checkTokenRoute,
        ApiRequestType.get,
        null,
        headers: {'Authorization': 'Bearer $accessToken'},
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

  Future<ApiTask<bool>> logout({required String token}) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.logoutRoute,
        ApiRequestType.post,
        {'token': token},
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

  /// Returns a fresh JWT for [token], or null on failure.
  Future<ApiTask<String>> refreshToken({required String token}) async {
    ApiTask<String> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.refreshTokenRoute,
        ApiRequestType.post,
        {'token': token},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        final newToken = response.data!['token'] as String?;
        if (newToken != null && newToken.isNotEmpty) {
          task.data = newToken;
          task.status = ApiStatus.success;
        } else {
          task.errorMessage = 'No token in refresh response';
          task.status = ApiStatus.fail;
        }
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
}
