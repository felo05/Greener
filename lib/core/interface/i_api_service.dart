import 'package:dio/dio.dart';

abstract class IApiService {
  Future<Response> get(
      {required String path, Map<String, dynamic>? queryParameters});
  Future<Response> post({
    required String path,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
  });
  void initialize();
}
