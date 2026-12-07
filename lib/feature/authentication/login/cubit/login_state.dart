part of 'login_cubit.dart';

@immutable
sealed class LoginState {}

final class LoginInitial extends LoginState {}

final class LoginErrorState extends LoginState {
  final String message;

  LoginErrorState(this.message);
}

final class LoginSuccessState extends LoginState {
  /// Set after a Google sign-in, for the welcome message (may be empty).
  LoginSuccessState({this.displayName});

  final String? displayName;
}

final class LoginLoadingState extends LoginState {}
