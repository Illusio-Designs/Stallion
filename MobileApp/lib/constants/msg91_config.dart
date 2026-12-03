/// MSG91 OTP widget credentials — pass at build time:
/// `flutter run --dart-define=MSG91_WIDGET_ID=... --dart-define=MSG91_TOKEN_AUTH=...`
///
/// Use the same values as `NEXT_PUBLIC_MSG91_WIDGET_ID` and
/// `NEXT_PUBLIC_MSG91_TOKEN_AUTH` from the web Frontend `.env`.
/// Enable **Mobile Integration** in the MSG91 widget dashboard.
class Msg91Config {
  static const widgetId = '366776695a50393732313837';
  static const tokenAuth = '426738T90VMci268c2c903P1';

  static bool get isConfigured => widgetId.isNotEmpty && tokenAuth.isNotEmpty;

  /// Digits only, with country code, no + (e.g. 919999999999).
  static String formatPhoneForMsg91(String phoneNumber) {
    if (phoneNumber.isEmpty) return '';
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('91')) return digits;
    if (digits.length == 10) return '91$digits';
    return digits;
  }
}
