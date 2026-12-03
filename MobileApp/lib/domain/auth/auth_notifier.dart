import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../constants/constants.dart';
import '../../constants/user_roles.dart';
import '../../data/repo/auth_repo.dart';
import '../../services/msg91/msg91_otp_service.dart';
import '../../utils/logger.dart';
import '../services/shared_pref_service.dart';
import 'auth_state.dart';

const _userNotFoundMessage =
    'User not found. Please ensure your phone number is registered. '
    'If you were just created by an administrator, please wait a few moments '
    'and try again, or contact your administrator.';

/// Sentinel reqId for OTP-bypass numbers (no MSG91 session).
const _bypassOtpReqId = '__bypass__';

class AuthNotifier extends StateNotifier<AuthState> {
  final SharedPrefService sharedPrefService;
  final AuthRepo authRepo;
  final Msg91OtpService _msg91 = Msg91OtpService.instance;

  AuthNotifier({required this.authRepo, required this.sharedPrefService})
    : super(const AuthState());

  /// Check user exists on backend, then send OTP via MSG91 SDK.
  Future<String?> checkUserAndSendOtp(
    String dialCode,
    String phoneNumber,
  ) async {
    final formattedPhone = '$dialCode$phoneNumber';

    final userExists = await authRepo.checkUser(formattedPhone);
    if (!userExists) {
      final err = (authRepo.errorMessage ?? '').toLowerCase();
      if (authRepo.lastHttpStatusCode == 400 ||
          err.contains('user not found')) {
        return _userNotFoundMessage;
      }
      return authRepo.errorMessage ?? 'Something went wrong. Please try again.';
    }

    // Dev/test numbers skip MSG91 entirely (backend also bypasses on login).
    if (isOtpBypassNumber(formattedPhone)) {
      state = state.copyWith(
        phoneNumber: formattedPhone,
        otpReqId: _bypassOtpReqId,
      );
      return null;
    }

    try {
      final reqId = await _msg91.sendOtp(formattedPhone);
      state = state.copyWith(phoneNumber: formattedPhone, otpReqId: reqId);
      return null;
    } catch (e) {
      logger.d('MSG91 sendOtp failed: $e');
      return e.toString().replaceFirst('StateError: ', '');
    }
  }

  /// Verify OTP via MSG91 SDK, then log in with the returned access token.
  Future<String?> verifyOtpAndLogin(String otp) async {
    final formattedPhone = state.phoneNumber;
    final reqId = state.otpReqId;
    if (formattedPhone == null) {
      return 'Phone number not found. Please try again.';
    }
    if (reqId == null) {
      return 'OTP session expired. Please request a new OTP.';
    }

    try {
      if (reqId == _bypassOtpReqId || isOtpBypassNumber(formattedPhone)) {
        return await login();
      }
      final accessToken = await _msg91.verifyOtp(reqId: reqId, otp: otp);
      final loginError = await login(accessToken: accessToken);
      return loginError;
    } catch (e) {
      logger.d('MSG91 verifyOtp failed: $e');
      return e.toString().replaceFirst('StateError: ', '');
    }
  }

  Future<String?> resendOtp() async {
    final reqId = state.otpReqId;
    if (reqId == null) {
      return 'OTP session expired. Please request a new OTP.';
    }
    if (reqId == _bypassOtpReqId) {
      return null;
    }
    try {
      await _msg91.resendOtp(reqId);
      return null;
    } catch (e) {
      logger.d('MSG91 resendOtp failed: $e');
      return e.toString().replaceFirst('StateError: ', '');
    }
  }

  Future<String?> login({String? accessToken}) async {
    final phoneNumber = state.phoneNumber;
    if (phoneNumber == null) {
      return 'Phone number not found. Please try again.';
    }
    final result = await authRepo.login(phoneNumber, accessToken: accessToken);
    if (result == null) {
      logger.d('Failed to login: ${authRepo.errorMessage}');
      state = state.copyWith(errorMessage: authRepo.errorMessage);
      return authRepo.errorMessage ?? 'Failed to login';
    }

    final role = authRepo.role;
    if (role == null || !allowedRoles.contains(role)) {
      // Token was already written by the repo — clear it so restart cannot
      // auto-enter as admin / office roles.
      await authRepo.logout();
      await sharedPrefService.clearAll();
      state = AuthState(
        phoneNumber: state.phoneNumber,
        otpReqId: state.otpReqId,
      );
      final label = role?.value ?? 'This account';
      return '$label is not authorized to use this app.';
    }

    state = state.copyWith(
      accessToken: result,
      clearPhoneNumber: true,
      clearOtpReqId: true,
      role: role,
    );
    return null;
  }

  Future<void> logout() async {
    await authRepo.logout();
    await sharedPrefService.clearAll();
    state = state.copyWith(
      accessToken: null,
      errorMessage: null,
      clearPhoneNumber: true,
      clearOtpReqId: true,
    );
  }

  Future<bool> checkToken() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      return false;
    } else {
      return await authRepo.checkToken(accessToken);
    }
  }
}
