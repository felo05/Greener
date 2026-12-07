import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/failure.dart';
import '../../repository/authentication_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authenticationRepository) : super(LoginInitial());
  final IAuthenticationRepository _authenticationRepository;

  Future<void> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (state is LoginLoadingState) return;
    emit(LoginLoadingState());
    final result = await _authenticationRepository.logInWithEmailAndPassword(
        email, password);
    result.fold(
      (failure) => emit(LoginErrorState(failure.message)),
      (_) => emit(LoginSuccessState()),
    );
  }

  /// Closing the Google sheet is not an error: the screen just goes back to
  /// its initial state.
  Future<void> signInWithGoogle() async {
    if (state is LoginLoadingState) return;
    emit(LoginLoadingState());
    final result = await _authenticationRepository.authenticateWithGoogle();
    result.fold(
      (failure) => emit(failure is CancelledFailure
          ? LoginInitial()
          : LoginErrorState(failure.message)),
      (name) => emit(LoginSuccessState(displayName: name)),
    );
  }
}
