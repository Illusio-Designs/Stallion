import '../data/models/paginated_response.dart';

PaginatedResponse<T> parsePaginatedList<T>(
  dynamic raw,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (raw is! Map<String, dynamic>) {
    throw FormatException(
      'Expected paginated response object, got ${raw.runtimeType}',
    );
  }
  return PaginatedResponse.fromJson(raw, fromJson);
}
