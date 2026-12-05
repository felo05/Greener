import 'package:dio/dio.dart';

abstract class IApiService {
  /// [cancelToken] lets callers abort the HTTP request (e.g. when a cubit is
  /// closed or a newer query replaces this one).
  Future<Response<dynamic>> get({
    required String path,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  });

  Future<Response<dynamic>> post({
    required String path,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  });

  void initialize();
}
