const int maxImageSize = 2 * 1024 * 1024; // 2MB in bytes

/// Numbers that skip MSG91 OTP (must match Backendjs `allowedNumbers`).
const List<String> allowedOtpBypassNumbers = [
  '+917600032000',
  '+917601010101',
  '+917602020202',
  '+917603030303',
  '+917600046416',
  '+917600032916',
];

bool isOtpBypassNumber(String phoneNumber) {
  final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
  return allowedOtpBypassNumbers.any(
    (n) => n.replaceAll(RegExp(r'\D'), '') == digits,
  );
}
