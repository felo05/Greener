import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';

part 'signup_state.dart';

class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this._authenticationRepository) : super(SignupInitial());
  final IAuthenticationRepository _authenticationRepository;

  Future<void> signupWithEmailAndPassword({
    required UserModel user,
    required String password,
    File? image,
  }) async {
    emit(SignupLoadingState());
    final result = await _authenticationRepository.signUpWithEmailAndPassword(
        password: password, user: user, image: image);
    result.fold(
      (failure) => emit(SignupErrorState(failure.message)),
      (_) => emit(SignupSuccessState()),
    );
  }
}
