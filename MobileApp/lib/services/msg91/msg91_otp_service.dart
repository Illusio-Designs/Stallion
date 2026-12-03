import 'package:sendotp_flutter_sdk/sendotp_flutter_sdk.dart';

import '../../constants/msg91_config.dart';
import '../../utils/logger.dart';

/// MSG91 OTP via the official [sendotp_flutter_sdk] package.
class Msg91OtpService {
  Msg91OtpService._();

  static final Msg91OtpService instance = Msg91OtpService._();

  static bool _initialized = false;

  static void initialize() {
    if (_initialized) return;
    if (!Msg91Config.isConfigured) {
      logger.d('MSG91 credentials not configured');
      return;
    }
    OTPWidget.initializeWidget(Msg91Config.widgetId, Msg91Config.tokenAuth);
    _initialized = true;
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError(
        'MSG91 OTP widget not initialized. '
        'Set MSG91_WIDGET_ID and MSG91_TOKEN_AUTH.',
      );
    }
  }

  String _errorMessage(Map<String, dynamic>? response, String fallback) {
    if (response == null) return fallback;
    return response['message']?.toString() ??
        response['error']?.toString() ??
        fallback;
  }

  bool _isSuccess(Map<String, dynamic>? response) =>
      response != null && response['type'] == 'success';

  String? _extractAccessToken(Map<String, dynamic> response) {
    final candidates = [
      response['access-token'],
      response['accessToken'],
      response['token'],
      response['message'],
    ];
    final jwt = RegExp(r'^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$');
    for (final value in candidates.whereType<String>()) {
      final token = value.trim();
      if (jwt.hasMatch(token)) return token;
    }
    return null;
  }

  /// Sends OTP; returns the MSG91 [reqId] needed for verify/retry.
  Future<String> sendOtp(String e164Phone) async {
    _ensureInitialized();
    final identifier = Msg91Config.formatPhoneForMsg91(e164Phone);
    logger.d('MSG91 sendOTP identifier=$identifier');
    final response = await OTPWidget.sendOTP({'identifier': identifier})
        .timeout(
          const Duration(seconds: 20),
          onTimeout: () => throw StateError(
            'MSG91 timed out sending OTP. Check network and widget config.',
          ),
        );
    logger.d('MSG91 sendOTP response=$response');
    if (!_isSuccess(response)) {
      throw StateError(_errorMessage(response, 'Failed to send OTP'));
    }
    final reqId = response!['message']?.toString();
    if (reqId == null || reqId.isEmpty) {
      throw StateError('OTP sent but no request ID returned');
    }
    return reqId;
  }

  /// Verifies OTP; returns JWT access token for backend login.
  Future<String> verifyOtp({required String reqId, required String otp}) async {
    _ensureInitialized();
    final response = await OTPWidget.verifyOTP({'reqId': reqId, 'otp': otp});
    if (!_isSuccess(response)) {
      throw StateError(_errorMessage(response, 'Invalid OTP'));
    }
    final token = _extractAccessToken(response!);
    if (token == null) {
      throw StateError('OTP verified but no access token returned');
    }
    return token;
  }

  /// [channel] null = widget default; 11 SMS, 4 Voice, 3 Email, 12 WhatsApp.
  Future<void> resendOtp(String reqId, {int? channel}) async {
    _ensureInitialized();
    final payload = <String, dynamic>{'reqId': reqId};
    if (channel != null) payload['retryChannel'] = channel;
    final response = await OTPWidget.retryOTP(payload);
    if (!_isSuccess(response)) {
      throw StateError(_errorMessage(response, 'Failed to resend OTP'));
    }
  }
}
