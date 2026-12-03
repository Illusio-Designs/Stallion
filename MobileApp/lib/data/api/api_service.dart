import 'package:dio/dio.dart';

import '../../constants/api_routes.dart';
import '../../utils/logger.dart';
import 'api_task.dart';

class ApiService {
  late final Dio dio;

  final Map<String, CancelToken> cancelTokens = {};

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

  void cancelActiveRequest(String requestId) {
    CancelToken? cancelToken = cancelTokens[requestId];
    if (cancelToken != null) {
      cancelTokens[requestId]?.cancel('Request $requestId cancelled by user');
      cancelTokens.remove(requestId);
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
    cancelTokens[url] = cancelToken;
    try {
      final Response<T> res;
      switch (type) {
        case ApiRequestType.post:
          res = await dio.post<T>(
            url,
            data: body,
            options: Options(headers: headers),
          );
          break;
        case ApiRequestType.put:
          res = await dio.put<T>(
            url,
            data: body,
            options: Options(headers: headers),
          );
          break;
        case ApiRequestType.delete:
          res = await dio.delete<T>(
            url,
            data: body,
            options: Options(headers: headers),
          );
          break;
        case ApiRequestType.get:
          res = await dio.get<T>(
            url,
            data: body,
            options: Options(headers: headers),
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
        task.status = ApiStatus.unauthorized;
        task.errorMessage = 'Unauthorized';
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
    }
    cancelTokens.remove(url);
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
