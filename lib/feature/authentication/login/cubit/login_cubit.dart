import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repository/authentication_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authenticationRepository) : super(LoginInitial());
  final IAuthenticationRepository _authenticationRepository;

  Future<void> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    emit(LoginLoadingState());
    final result =
        await _authenticationRepository.logInWithEmailAndPassword(email, password);
    result.fold(
      (failure) => emit(LoginErrorState(failure.message)),
      (_) => emit(LoginSuccessState()),
    );
  }
}
