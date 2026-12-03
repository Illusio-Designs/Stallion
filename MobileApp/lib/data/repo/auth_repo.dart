import '../../constants/user_roles.dart';
import '../../domain/services/shared_pref_service.dart';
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

  Future<String?> verifyOtp(String phoneNumber, String otp) async {
    final response = await authApiService.verifyOtp(
      phoneNumber: phoneNumber,
      otp: otp,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = null;
      return response.data;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  /// Verifies MSG91 widget's JWT [accessToken] server-side.
  /// Pass the returned verification ticket to [login].
  Future<String?> verifyToken(String accessToken, {String? phoneNumber}) async {
    final response = await authApiService.verifyToken(
      accessToken: accessToken,
      phoneNumber: phoneNumber,
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _errorMessage = null;
      return response.data;
    } else {
      _errorMessage = response.errorMessage;
      return null;
    }
  }

  /// Logs in and returns the JWT token on success, or null on failure.
  ///
  /// Pass [accessToken] (MSG91 widget JWT) to combine OTP verification and
  /// login in a single server call. Pass the ticket for the two-step flow.
  Future<String?> login(
    String phoneNumber, {
    String? accessToken,
    String? verificationTicket,
  }) async {
    final response = await authApiService.login(
      phoneNumber: phoneNumber,
      accessToken: accessToken,
      verificationTicket: verificationTicket,
    );
    _lastHttpStatusCode = response.httpStatusCode;
    final session = response.data;
    _role = null;
    if (response.status != ApiStatus.success || session == null) {
      _errorMessage = response.errorMessage;
      return null;
    }

    final role = selectMobileRole(session.roles, preferred: session.role);
    if (role == null) {
      await authApiService.logout(token: session.token);
      _errorMessage = 'This account is not authorized to use this app.';
      return null;
    }

    await sharedPrefService.setRole(role.roleName);
    await sharedPrefService.setAccessToken(session.token);
    _role = role;
    _errorMessage = null;
    return session.token;
  }

  Future<void> logout() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isNotEmpty) {
      // Best-effort server logout; always clear local session afterward.
      await authApiService.logout(token: accessToken);
    }
    await sharedPrefService.removeAccessToken();
    await sharedPrefService.removeRole();
    _role = null;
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
