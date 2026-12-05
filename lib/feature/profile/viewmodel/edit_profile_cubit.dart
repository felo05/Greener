import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../authentication/model/user_model.dart';
import '../repository/i_profile_repository.dart';

part 'edit_profile_state.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit(this._profileRepository) : super(EditProfileInitial());

  final IProfileRepository _profileRepository;

  /// Saves a new name and/or photo. Unchanged fields are left untouched.
  Future<void> editProfile({String? newName, File? image}) async {
    emit(EditProfileLoading());
    final result = await _profileRepository.updateProfile(
        newName: newName, newImage: image);
    if (isClosed) return;
    result.fold(
      (failure) => emit(EditProfileError(failure.message)),
      (user) => emit(EditProfileSuccess(user)),
    );
  }
}
