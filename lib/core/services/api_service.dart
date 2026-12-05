import 'package:dio/dio.dart';

import '../constants/kapi.dart';
import '../interface/i_api_service.dart';

class ApiService implements IApiService {
  ApiService._privateConstructor();
  static final ApiService instance = ApiService._privateConstructor();
  static const Duration _connectTimeout = Duration(seconds: 15);
  static const Duration _transferTimeout = Duration(seconds: 30);
  Dio? _dio;
  @override
  void initialize() {
    _dio = Dio(
      BaseOptions(
        queryParameters: {"key": KApi.perenualApiKey},
        baseUrl: KApi.perenualBaseUrl,
        // Single source of truth for network timeouts; repositories must not
        // add their own `.timeout(...)` wrappers.
        connectTimeout: _connectTimeout,
        sendTimeout: _transferTimeout,
        receiveTimeout: _transferTimeout,
        headers: {
          "Content-Type": "application/json",
          "key": KApi.perenualApiKey,
        },
      ),
    );
  }

  Dio get _client {
    final dio = _dio;
    if (dio == null) {
      throw StateError('ApiService.initialize() must be called before use');
    }
    return dio;
  }

  @override
  Future<Response<dynamic>> get({
    required String path,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _client.get<dynamic>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Response<dynamic>> post({
    required String path,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  }) {
    return _client.post<dynamic>(
      path,
      queryParameters: queryParameters,
      data: body,
      cancelToken: cancelToken,
    );
  }
}
