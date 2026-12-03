/// Parses a value that may be num or String from API (e.g. "500" or 500).
double doubleFromJson(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

/// Parses display prices that may include currency symbols/commas (e.g. "₹2,090").
double parseMoney(String? value) {
  if (value == null || value.isEmpty) return 0.0;
  final cleaned = value.replaceAll(RegExp(r'[^\d.]'), '');
  return double.tryParse(cleaned) ?? 0.0;
}

/// Unit price for cart display: prefer WHP, fall back to MRP.
double productUnitPrice({String? whp, String? mrp}) {
  final fromWhp = parseMoney(whp);
  if (fromWhp > 0) return fromWhp;
  return parseMoney(mrp);
}

int intFromJson(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? nullableIntFromJson(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value);
    return parsed;
  }
  return null;
}

/// Accepts a String or a number from the API (e.g. pincode 380001 vs "380001").
String? nullableStringFromJson(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

String stringFromJson(dynamic value) => value?.toString() ?? '';

double? nullableDoubleFromJson(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
