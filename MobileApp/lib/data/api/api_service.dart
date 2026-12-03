import 'package:dio/dio.dart';

import '../../constants/api_routes.dart';
import '../../utils/logger.dart';
import 'api_task.dart';

class ApiService {
  late final Dio dio;

  final Map<String, Set<CancelToken>> _cancelTokens = {};

  ApiService() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiRoutes.baseUrl,
        responseType: ResponseType.json,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
      ),
    );
  }

  void cancelActiveRequest(String url) {
    final tokens = _cancelTokens.remove(url);
    if (tokens == null) return;
    for (final token in tokens) {
      token.cancel('Request cancelled by user');
    }
  }

  Future<ApiTask<T>> sendReq<T>(
    String url,
    ApiRequestType type,
    Object? body, {
    Map<String, String>? headers,
  }) async {
    ApiTask<T> task = ApiTask.empty();
    CancelToken cancelToken = CancelToken();
    final tokens = _cancelTokens.putIfAbsent(url, () => <CancelToken>{});
    tokens.add(cancelToken);
    try {
      final Response<T> res;
      switch (type) {
        case ApiRequestType.post:
          res = await dio.post<T>(
            url,
            data: body,
            options: Options(headers: headers),
            cancelToken: cancelToken,
          );
          break;
        case ApiRequestType.put:
          res = await dio.put<T>(
            url,
            data: body,
            options: Options(headers: headers),
            cancelToken: cancelToken,
          );
          break;
        case ApiRequestType.delete:
          res = await dio.delete<T>(
            url,
            data: body,
            options: Options(headers: headers),
            cancelToken: cancelToken,
          );
          break;
        case ApiRequestType.get:
          res = await dio.get<T>(
            url,
            data: body,
            options: Options(headers: headers),
            cancelToken: cancelToken,
          );
      }
      if (res.statusCode == 200 || res.statusCode == 201) {
        task.data = res.data;
        task.status = ApiStatus.success;
      } else {
        final resData = res.data;
        final Object? rawMsg = resData is Map
            ? (resData['message'] ?? resData['error'])
            : null;
        task.errorMessage = rawMsg?.toString() ?? '';
        logger.d('response ${res.data}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        final data = e.response?.data;
        final message = data is Map ? (data['error'] ?? data['message']) : null;
        task.status = ApiStatus.unauthorized;
        task.httpStatusCode = 401;
        final detail = message?.toString().trim() ?? '';
        task.errorMessage = detail.isEmpty ? 'Unauthorized' : detail;
        return task;
      }
      if (CancelToken.isCancel(e)) {
        task.status = ApiStatus.requestCancelled;
        task.errorMessage = 'Request Cancelled by user';
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        task.data = null;
        task.status = ApiStatus.serverError;
        task.errorMessage =
            'Server timed out. Check that the backend is running.';
        logger.d('timeout ${e.type} $url');
      } else if (e.type == DioExceptionType.connectionError) {
        task.data = null;
        task.status = ApiStatus.serverError;
        task.errorMessage =
            'Cannot reach server. Check your connection and backend URL.';
        logger.d('connection error $url: ${e.message}');
      } else {
        logger.d('error ${e.response?.statusCode} ${e.response?.data}');
        task.data = null;
        task.status = ApiStatus.serverError;
        task.httpStatusCode = e.response?.statusCode;
        final responseData = e.response?.data;
        logger.d('responseData ${responseData?.runtimeType}');
        if (responseData is Map<String, dynamic>) {
          final rawMessage = responseData['message'] ?? responseData['error'];
          task.errorMessage = rawMessage?.toString() ?? '';
        } else {
          task.errorMessage = responseData?.toString() ?? '';
        }
        logger.d('Error response ${task.errorMessage}');
      }
    } finally {
      tokens.remove(cancelToken);
      if (tokens.isEmpty && identical(_cancelTokens[url], tokens)) {
        _cancelTokens.remove(url);
      }
    }
    return task;
  }

  Future<bool> checkConnection() async {
    try {
      final response = await dio.get<dynamic>(ApiRoutes.baseUrl);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

enum ApiRequestType { get, post, put, delete }
