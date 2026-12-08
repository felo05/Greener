import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/utils/failure.dart';
import '../../../core/services/api_service/i_api_service.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/storage_service/i_storage_service.dart';
import '../../authentication/model/user_model.dart';
import 'i_profile_repository.dart';
import '../../../core/services/crashlytics_service/report_failure.dart';

/// Profile updates. A new photo replaces the old one in Storage: the old file
/// is deleted once the profile points at the new one, and a new upload is
/// deleted again if the profile can't be saved, so no unused files pile up.
class ProfileRepository implements IProfileRepository {
  ProfileRepository({
    required IStorageService storageService,
    required FirebaseFirestore fireStore,
    required IApiService apiService,
    required ICrashlyticsService crashlytics,
  })  : _storageService = storageService,
        _fireStore = fireStore,
        _apiService = apiService,
        _crashlytics = crashlytics;

  final IStorageService _storageService;
  final FirebaseFirestore _fireStore;
  final IApiService _apiService;
  final ICrashlyticsService _crashlytics;

  @override
  UserModel? currentUser() => _storageService.getUser();

  @override
  Future<Either<Failure, UserModel>> updateProfile({
    String? newName,
    File? newImage,
  }) async {
    final userId = _storageService.getId();
    if (userId == null) {
      return const Left(AuthFailure('errors.not_logged_in'));
    }

    final current = _storageService.getUser() ?? UserModel();
    String? uploaded;
    var saved = false;
    try {
      final updates = <String, dynamic>{};
      final name = newName?.trim();
      if (name != null && name.isNotEmpty) updates['name'] = name;

      if (newImage != null) {
        uploaded = await _apiService.uploadProfileImage(
            userId: userId, image: newImage);
        updates['image'] = uploaded;
      }

      if (updates.isEmpty) return Right(current);

      await _fireStore
          .collection(FirestorePaths.users)
          .doc(userId)
          .update(updates);
      saved = true;

      final updated = UserModel(
        email: current.email,
        name: updates['name'] as String? ?? current.name,
        image: uploaded ?? current.image,
      );
      await _storageService.setUser(updated);

      final oldImage = current.image;
      if (uploaded != null && oldImage != null && oldImage != uploaded) {
        await _deleteImage(userId, oldImage,
            reason: 'Could not delete the old profile picture');
      }
      return Right(updated);
    } catch (e, stack) {
      // Not saved: nothing refers to the new upload.
      if (uploaded != null && !saved) {
        await _deleteImage(userId, uploaded,
            reason: 'Could not delete an unused profile picture');
      }
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Could not update profile',
          fallbackMessage: 'errors.profile_update_failed'));
    }
  }

  /// Best effort: a leftover file costs a little storage, not a failed update.
  Future<void> _deleteImage(String userId, String imageUrl,
      {required String reason}) async {
    try {
      await _apiService.deleteProfileImage(userId: userId, imageUrl: imageUrl);
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack, reason: reason);
    }
  }
}
