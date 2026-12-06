import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../core/utils/failure.dart';
import '../../authentication/model/user_model.dart';

abstract class IProfileRepository {
  /// The signed-in user as stored on this device, or null.
  UserModel? currentUser();

  /// Updates only what changed: [newName] when not null, the photo when
  /// [newImage] is given. Saves to Firestore and to local storage and returns
  /// the updated user.
  Future<Either<Failure, UserModel>> updateProfile({
    String? newName,
    File? newImage,
  });
}
