class ApiTask<T> {
  ApiStatus status;
  T? data;
  String errorMessage;
  int? httpStatusCode;

  ApiTask.empty({
    this.status = ApiStatus.unknown,
    this.data,
    this.errorMessage = '',
    this.httpStatusCode,
  });
}

enum ApiStatus {
  success,
  fail,
  serverError,
  unknown,
  requestCancelled,
  unauthorized,
}
