import '../../constants/user_roles.dart';
import '../../domain/services/shared_pref_service.dart';
import '../../utils/extension/list_utility.dart';
import '../../utils/logger.dart';
import '../api/api_task.dart';
import '../api/auth_api_service.dart';

class AuthRepo {
  final SharedPrefService sharedPrefService;
  final AuthApiService authApiService;
  AuthRepo({required this.sharedPrefService, required this.authApiService});

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserRoles? _role;
  UserRoles? get role => _role;

  int? _lastHttpStatusCode;
  int? get lastHttpStatusCode => _lastHttpStatusCode;

  Future<bool> checkUser(String phoneNumber) async {
    final response = await authApiService.checkUser(phoneNumber: phoneNumber);
    _lastHttpStatusCode = response.httpStatusCode;
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = null;
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  Future<bool> sendOtp(String phoneNumber) async {
    final response = await authApiService.sendOtp(phoneNumber: phoneNumber);
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = null;
      return true;
    } else {
      logger.d('Failed to send OTP: ${response.errorMessage}');
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  Future<bool> verifyOtp(String phoneNumber, String otp) async {
    final response = await authApiService.verifyOtp(
      phoneNumber: phoneNumber,
      otp: otp,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = null;
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  /// Verifies MSG91 widget's JWT [accessToken] server-side.
  /// After success, call [login] without an accessToken (phone is now marked
  /// verified) or use the single-call path: [login(accessToken: accessToken)].
  Future<bool> verifyToken(String accessToken, {String? phoneNumber}) async {
    final response = await authApiService.verifyToken(
      accessToken: accessToken,
      phoneNumber: phoneNumber,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = null;
      return true;
    } else {
      _errorMessage = response.errorMessage;
      return false;
    }
  }

  /// Logs in and returns the JWT token on success, or null on failure.
  ///
  /// Pass [accessToken] (MSG91 widget JWT) to combine OTP verification and
  /// login in a single server call. Omit for the manual OTP flow where
  /// [verifyOtp] was already called.
  Future<String?> login(String phoneNumber, {String? accessToken}) async {
    final response = await authApiService.login(
      phoneNumber: phoneNumber,
      accessToken: accessToken,
    );
    var length = (response.data?.length ?? 0);
    if (response.status == ApiStatus.success &&
        response.data != null &&
        length >= 0) {
      await sharedPrefService.setAccessToken(response.data![0]!);
      if (length >= 2) {
        await sharedPrefService.setRole(response.data![1]!);
        _role = UserRoles.values.firstWhereOrNull(
          (e) => e.roleName == (response.data?[1] ?? ''),
        );
      }
      _errorMessage = null;
      return response.data![0]!;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  Future<void> logout() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isNotEmpty) {
      // Best-effort server logout; always clear local session afterward.
      await authApiService.logout(token: accessToken);
    }
    await sharedPrefService.removeAccessToken();
    await sharedPrefService.removeRole();
  }

  /// Refreshes the stored JWT. Returns the new token, or null on failure.
  Future<String?> refreshToken() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return null;
    }
    final response = await authApiService.refreshToken(token: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      await sharedPrefService.setAccessToken(response.data!);
      _errorMessage = null;
      return response.data!;
    }
    _errorMessage = response.errorMessage;
    return null;
  }

  Future<bool> checkToken(String accessToken) async {
    final response = await authApiService.checkToken(accessToken: accessToken);
    if (response.status == ApiStatus.success && response.data != null) {
      return true;
    } else {
      return false;
    }
  }
}
