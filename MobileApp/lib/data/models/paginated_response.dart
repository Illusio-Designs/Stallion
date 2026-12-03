import 'pagination_model.dart';

class PaginatedResponse<T> {
  final List<T> data;
  final PaginationModel pagination;

  const PaginatedResponse({required this.data, required this.pagination});

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final rawData = json['data'] as List<dynamic>;
    return PaginatedResponse(
      data: rawData.map((e) => fromJson(e as Map<String, dynamic>)).toList(),
      pagination: PaginationModel.fromJson(
        json['pagination'] as Map<String, dynamic>,
      ),
    );
  }
}
