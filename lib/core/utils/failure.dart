import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Single error type returned by every repository as `Either<Failure, T>`.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [runtimeType, message];

  @override
  String toString() => message;
}

/// The server answered with an error (4xx/5xx or an unexpected payload).
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// No connection, timeout or similar transport problem.
final class NetworkFailure extends Failure {
  const NetworkFailure(
      [super.message = 'Please check your internet connection']);
}

/// Firebase Auth / Google sign-in problem.
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// The user cancelled an action (e.g. closed the Google sign-in sheet).
final class CancelledFailure extends Failure {
  const CancelledFailure([super.message = 'Cancelled']);
}

/// Anything not covered above.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred']);
}

/// Converts any caught exception into a [Failure].
Failure mapExceptionToFailure(Object error, {String? fallbackMessage}) {
  if (error is Failure) return error;

  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure('Request timed out - please try again');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.cancel:
        return const CancelledFailure('Request cancelled');
      default:
        return ServerFailure(
          _messageFromResponseData(error.response?.data) ??
              fallbackMessage ??
              'Server error',
          statusCode: error.response?.statusCode,
        );
    }
  }

  if (error is TimeoutException) {
    return const NetworkFailure('Request timed out - please try again');
  }

  if (error is FirebaseException) {
    // Offline / unreachable: let the UI offer a retry instead of blaming
    // the user's credentials or the server.
    if (const {'network-request-failed', 'unavailable'}.contains(error.code)) {
      return const NetworkFailure();
    }
    if (error is FirebaseAuthException) {
      return AuthFailure(error.message ?? error.code);
    }
    return ServerFailure(error.message ?? error.code);
  }

  return UnexpectedFailure(fallbackMessage ?? error.toString());
}

/// Safely reads `message` from a response body that may not be a map.
String? _messageFromResponseData(Object? data) {
  final message = data is Map ? data['message'] : null;
  if (message is String) return message;
  if (data is String && data.isNotEmpty && data.length < 200) return data;
  return null;
}
