import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repository/authentication_repository.dart';

part 'reset_password_state.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit(this._authenticationRepository)
      : super(ResetPasswordInitial());

  final IAuthenticationRepository _authenticationRepository;

  Future<void> resetPassword(String email) async {
    emit(ResetPasswordLoadingState());
    final result =
        await _authenticationRepository.sendPasswordResetEmail(email);
    if (isClosed) return;
    result.fold(
      (failure) => emit(ResetPasswordErrorState(failure.message)),
      (_) => emit(ResetPasswordSuccessState()),
    );
  }
}
