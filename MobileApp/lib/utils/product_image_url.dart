import '../constants/api_routes.dart';

String productImageUrl(String raw) {
  if (raw.startsWith('http')) return raw;
  if (raw.startsWith('uploads/')) return '${ApiRoutes.baseUrl}/$raw';
  return '${ApiRoutes.baseUrl}/uploads/products/$raw';
}
