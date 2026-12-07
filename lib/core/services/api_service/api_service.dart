import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../constants/kapi.dart';
import '../../utils/image_mime_type.dart';
import 'i_api_service.dart';

/// HTTP client for the Perenual API, plus profile-picture uploads to
/// Firebase Storage.
///
/// The API key isn't bundled in the app: it's read from Firestore
/// ([KApi.perenualKeyDoc]) on the first request, kept in memory for the rest
/// of the session, and added to every request by an interceptor.
///
/// Profile pictures go under `users/{uid}/`. storage.rules lets only the
/// signed-in owner write there (images under 5 MB), so uploads must happen
/// after Firebase Auth has signed the user in.
class ApiService implements IApiService {
  ApiService({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
  })  : _firestore = firestore,
        _storage = storage;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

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

  @override
  Future<String> uploadProfileImage({
    required String userId,
    required File image,
  }) async {
    final contentType = await _contentType(image);
    // A new name per upload, so cached images of the old URL never go stale.
    final ref = _storage.ref(profileImagePath(
      userId,
      DateTime.now().millisecondsSinceEpoch,
      contentType,
    ));
    await ref.putFile(image, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  @override
  Future<void> deleteProfileImage({
    required String userId,
    required String imageUrl,
  }) async {
    final path = storagePathFromDownloadUrl(imageUrl);
    if (path == null || !path.startsWith('users/$userId/')) return;
    await _storage.ref(path).delete();
  }

  /// The object path in a Firebase Storage download URL
  /// (`https://firebasestorage.googleapis.com/v0/b/<bucket>/o/<path>?...`),
  /// or null for any other URL.
  ///
  /// Parsed here rather than with `FirebaseStorage.refFromURL`, which only
  /// checks the URL in debug builds.
  static String? storagePathFromDownloadUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host != 'firebasestorage.googleapis.com') {
      return null;
    }
    // pathSegments are decoded: users%2Fu1%2Fa.jpg is one segment.
    final segments = uri.pathSegments;
    if (segments.length != 5 || segments[0] != 'v0' || segments[1] != 'b' ||
        segments[3] != 'o') {
      return null;
    }
    return segments[4];
  }

  static Future<String> _contentType(File image) async {
    final header = <int>[];
    await for (final chunk in image.openRead(0, 12)) {
      header.addAll(chunk);
    }
    return imageMimeType(Uint8List.fromList(header));
  }

  static String profileImagePath(
          String userId, int timestamp, String contentType) =>
      'users/$userId/profile_$timestamp.${contentType.split('/').last}';
}
