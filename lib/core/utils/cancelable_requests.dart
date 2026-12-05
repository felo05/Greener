import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Gives a cubit one in-flight HTTP request at a time.
///
/// [newRequestToken] aborts the previous request (the HTTP call really stops,
/// not just its result being ignored) and returns a token for the next one.
/// Everything is cancelled when the cubit closes.
mixin CancelableRequests<S> on Cubit<S> {
  CancelToken? _cancelToken;

  CancelToken newRequestToken() {
    _cancelToken?.cancel('Superseded by a newer request');
    return _cancelToken = CancelToken();
  }

  void cancelRequests() {
    _cancelToken?.cancel('Cancelled');
    _cancelToken = null;
  }

  @override
  Future<void> close() {
    cancelRequests();
    return super.close();
  }
}
