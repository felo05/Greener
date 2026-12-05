import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';

import '../constants/kapi.dart';
import '../interface/i_api_service.dart';

/// HTTP client for the Perenual API.
///
/// The API key isn't bundled in the app: it's read from Firestore
/// ([KApi.perenualKeyDoc]) on the first request, kept in memory for the rest
/// of the session, and added to every request by an interceptor.
class ApiService implements IApiService {
  ApiService({required FirebaseFirestore firestore}) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  static const Duration _connectTimeout = Duration(seconds: 15);
  static const Duration _transferTimeout = Duration(seconds: 30);
  Dio? _dio;

  /// Shared by concurrent requests so the key is fetched only once.
  Future<String>? _apiKey;

  @override
  void initialize() {
    _dio = Dio(
      BaseOptions(
        baseUrl: KApi.perenualBaseUrl,
        // Single source of truth for network timeouts; repositories must not
        // add their own `.timeout(...)` wrappers.
        connectTimeout: _connectTimeout,
        sendTimeout: _transferTimeout,
        receiveTimeout: _transferTimeout,
        headers: {'Accept': 'application/json'},
      ),
    )..interceptors.add(InterceptorsWrapper(onRequest: _addApiKey));
  }

  void _addApiKey(RequestOptions options, RequestInterceptorHandler handler) {
    // Must always call the handler, or the request never completes.
    _loadApiKey().then(
      (key) {
        options.queryParameters['key'] = key;
        handler.next(options);
      },
      onError: (Object e) => handler.reject(DioException(
        requestOptions: options,
        error: e,
        message: 'Could not load the plant service configuration',
      )),
    );
  }

  Future<String> _loadApiKey() async {
    final pending = _apiKey ??= _fetchApiKey();
    try {
      return await pending;
    } catch (_) {
      if (identical(_apiKey, pending)) _apiKey = null; // retry next request
      rethrow;
    }
  }

  Future<String> _fetchApiKey() async {
    final snapshot = await _firestore.doc(KApi.perenualKeyDoc).get();
    final key = snapshot.data()?[KApi.perenualKeyField];
    if (key is! String || key.trim().isEmpty) {
      throw StateError('Missing ${KApi.perenualKeyField} in '
          '${KApi.perenualKeyDoc}');
    }
    return key.trim();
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
