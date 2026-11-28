import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repository/authentication_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authenticationRepository) : super(LoginInitial());
  final IAuthenticationRepository _authenticationRepository;
  loginWithEmailAndPassword({required String email, required String password}) {
    emit(LoginLoadingState());
    _authenticationRepository
        .logInWithEmailAndPassword(email, password)
        .then((value) {
      if (value == null) {
        emit(LoginSuccessState());
      } else {
        emit(LoginErrorState(value));
      }
    });
  }
}
