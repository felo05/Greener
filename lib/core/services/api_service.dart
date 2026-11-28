import 'package:dio/dio.dart';

import '../constants/kapi.dart';
import '../interface/i_api_service.dart';

class ApiService implements IApiService {
  ApiService._privateConstructor();
  static final ApiService instance = ApiService._privateConstructor();
  Dio? _dio;
  @override
  void initialize() {
    _dio = Dio(
      BaseOptions(
        queryParameters: {"key": KApi.perenualApiKey},
        baseUrl: KApi.perenualBaseUrl,
        receiveTimeout: const Duration(
          seconds: 120,
        ),
        sendTimeout: const Duration(
          seconds: 120,
        ),
        connectTimeout: const Duration(
          seconds: 120,
        ),
        headers: {
          "Content-Type": "application/json",
          "key": KApi.perenualApiKey,
        },
      ),
    );
  }

  //Get
  @override
  Future<Response> get({
    required String path,
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio!.get(path, queryParameters: queryParameters);
  }

  @override
  Future<Response> post({
    required String path,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    return await _dio!.post(
      path,
      queryParameters: queryParameters,
      data: body,
    );
  }
}
