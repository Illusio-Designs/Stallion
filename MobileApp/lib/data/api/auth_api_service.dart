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

  Future<ApiTask<bool>> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.verifyOtpRoute,
        ApiRequestType.post,
        {'phoneNumber': phoneNumber, 'otp': otp},
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = true;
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

  /// Verifies the MSG91 OTP widget's JWT access token server-side.
  /// Used in the single-call login flow: widget returns [accessToken] after
  /// the user completes OTP, then call [login] with that token directly.
  Future<ApiTask<bool>> verifyToken({
    required String accessToken,
    String? phoneNumber,
  }) async {
    ApiTask<bool> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{'accessToken': accessToken};
      if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.verifyTokenRoute,
        ApiRequestType.post,
        body,
      );
      if (response.status == ApiStatus.success && response.data != null) {
        task.data = true;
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

  /// Logs in and returns [token, role].
  ///
  /// Pass [accessToken] (from the MSG91 OTP widget) to verify OTP and log in
  /// in a single call. Omit it when a prior [verifyOtp] call already marked
  /// the phone as verified (manual OTP entry flow).
  Future<ApiTask<List<String?>>> login({
    required String phoneNumber,
    String? accessToken,
  }) async {
    ApiTask<List<String?>> task = ApiTask.empty();
    try {
      final body = <String, dynamic>{'phoneNumber': phoneNumber};
      if (accessToken != null) body['accessToken'] = accessToken;
      final response = await sendReq<Map<String, dynamic>>(
        ApiRoutes.loginRoute,
        ApiRequestType.post,
        body,
      );
      if (response.status == ApiStatus.success && response.data != null) {
        var token = response.data?['token'] as String?;
        var role = response.data?['role'] as String?;
        task.data = [token, role];
        task.status = ApiStatus.success;
      } else {
        task.data = null;
        task.errorMessage = response.errorMessage;
        task.status = ApiStatus.fail;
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
