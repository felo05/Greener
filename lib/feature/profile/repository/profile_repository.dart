import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../core/utils/failure.dart';
import '../../../core/services/interface/i_profile_image_storage.dart';
import '../../../core/services/storage_service/i_storage_service.dart';
import '../../authentication/model/user_model.dart';
import 'i_profile_repository.dart';

class ProfileRepository implements IProfileRepository {
  ProfileRepository({
    required IStorageService storageService,
    required FirebaseFirestore fireStore,
    required IProfileImageStorage imageStorage,
  })  : _storageService = storageService,
        _fireStore = fireStore,
        _imageStorage = imageStorage;

  final IStorageService _storageService;
  final FirebaseFirestore _fireStore;
  final IProfileImageStorage _imageStorage;

  @override
  UserModel? currentUser() => _storageService.getUser();

  @override
  Future<Either<Failure, UserModel>> updateProfile({
    String? newName,
    File? newImage,
  }) async {
    final userId = _storageService.getId();
    if (userId == null) {
      return const Left(AuthFailure('You are not logged in'));
    }

    try {
      final updates = <String, dynamic>{};
      final name = newName?.trim();
      if (name != null && name.isNotEmpty) updates['name'] = name;

      if (newImage != null) {
        updates['image'] = await _imageStorage.uploadProfileImage(
            userId: userId, image: newImage);
      }

      final current = _storageService.getUser() ?? UserModel();
      if (updates.isEmpty) return Right(current);

      await _fireStore.collection('users').doc(userId).update(updates);

      final updated = UserModel(
        email: current.email,
        name: updates['name'] as String? ?? current.name,
        image: updates['image'] as String? ?? current.image,
      );
      await _storageService.setUser(updated);
      return Right(updated);
    } catch (e) {
      return Left(mapExceptionToFailure(e,
          fallbackMessage: 'Could not update profile'));
    }
  }
}
