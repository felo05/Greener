import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';

part 'signup_state.dart';

class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this._authenticationRepository) : super(SignupInitial());
  final IAuthenticationRepository _authenticationRepository;
  void signupWithEmailAndPassword({
    required UserModel user,
    required String password,
    File? image,
  }) {
    emit(SignupLoadingState());
    _authenticationRepository
        .signUpWithEmailAndPassword(
            password: password, user: user, image: image)
        .then((value) {
      if (value == null) {
        emit(SignupSuccessState());
      } else {
        emit(SignupErrorState(value));
      }
    });
  }
}
