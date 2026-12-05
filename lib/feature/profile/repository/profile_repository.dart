import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/interface/i_storage_service.dart';
import '../../authentication/model/user_model.dart';
import 'i_profile_repository.dart';

class ProfileRepository implements IProfileRepository {
  ProfileRepository({
    required IStorageService storageService,
    required FirebaseFirestore fireStore,
    required SupabaseClient supabase,
  })  : _storageService = storageService,
        _fireStore = fireStore,
        _supabase = supabase;

  final IStorageService _storageService;
  final FirebaseFirestore _fireStore;
  final SupabaseClient _supabase;

  static const String _bucket = 'greener';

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
        final fileName =
            '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _supabase.storage.from(_bucket).upload(fileName, newImage);
        updates['image'] =
            _supabase.storage.from(_bucket).getPublicUrl(fileName);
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
