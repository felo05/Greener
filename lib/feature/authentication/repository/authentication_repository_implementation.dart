import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';

import '../../../core/constants/kapi.dart';
import '../../../core/utils/failure.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/notification_service/i_notification_service.dart';
import '../../../core/services/api_service/i_api_service.dart';
import '../../../core/services/storage_service/i_storage_service.dart';
import '../model/user_model.dart';

class AuthenticationRepository implements IAuthenticationRepository {
  AuthenticationRepository({
    required IStorageService storageService,
    required INotificationService notificationService,
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore fireStore,
    required IApiService apiService,
    required GoogleSignIn googleSignIn,
    required ICrashlyticsService crashlytics,
  })  : _storageService = storageService,
        _notificationService = notificationService,
        _firebaseAuth = firebaseAuth,
        _fireStore = fireStore,
        _apiService = apiService,
        _googleSignIn = googleSignIn,
        _crashlytics = crashlytics;

  final IStorageService _storageService;
  final INotificationService _notificationService;
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _fireStore;
  final IApiService _apiService;
  final GoogleSignIn _googleSignIn;
  final ICrashlyticsService _crashlytics;
  bool _googleInitialized = false;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    // Client IDs are public identifiers, defined in KApi.
    await _googleSignIn.initialize(
      clientId: Platform.isIOS ? KApi.googleIosClientId : null,
      serverClientId: KApi.googleServerClientId,
    );
    _googleInitialized = true;
  }

  Future<void> _saveUserLocally(String id, UserModel user) async {
    await _storageService.setId(id);
    await _storageService.setUser(user);
  }

  Future<void> _clearLocalSession() async {
    await _storageService.removeUser();
    await _storageService.removeId();
    await _notificationService.clearAll();
  }

  Future<void> _addUserCloud({required UserModel user}) async {
    await _fireStore.collection('users').doc(_firebaseAuth.currentUser?.uid).set({
      'name': user.name,
      'email': user.email,
      "image": user.image,
      "favorite": <int>[],
      "garden": <int>[],
    });
  }

  @override
  Future<Either<Failure, String>> authenticateWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      await _googleSignIn.signOut();

      final GoogleSignInAccount googleUser;
      try {
        googleUser = await _googleSignIn.authenticate();
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          return const Left(CancelledFailure('Sign-in cancelled by user'));
        }
        return Left(AuthFailure(e.description ?? e.code.name));
      }

      final googleAuth = googleUser.authentication;
      if (googleAuth.idToken == null) {
        return const Left(AuthFailure('No ID token received from Google'));
      }

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        return const Left(AuthFailure('Authentication failed'));
      }

      if (!(userCredential.additionalUserInfo?.isNewUser ?? false)) {
        final doc = await _fireStore.collection('users').doc(user.uid).get();
        final userData = doc.data();
        if (!doc.exists || userData == null) {
          return const Left(AuthFailure('User document not found'));
        }

        final userModel = UserModel.fromJson(userData);
        await _saveUserLocally(user.uid, userModel);

        final garden = userData["garden"] as List<dynamic>?;
        if (garden != null && garden.isNotEmpty) {
          await _restoreReminders(garden);
        }
      } else {
        final newUser = UserModel(
          email: googleUser.email,
          name: googleUser.displayName ?? 'User',
          image: googleUser.photoUrl,
        );

        await _fireStore.collection('users').doc(user.uid).set(newUser.toJson());
        await _saveUserLocally(user.uid, newUser);
      }

      return Right(user.displayName ?? '');
    } catch (e) {
      return Left(mapExceptionToFailure(e, fallbackMessage: 'Authentication error'));
    }
  }

  @override
  Future<Either<Failure, Unit>> logInWithEmailAndPassword(
      String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
          email: email, password: password);
      final response =
          (await _fireStore.collection('users').doc(credential.user?.uid).get())
              .data();
      if (response == null) {
        return const Left(AuthFailure('User data not found'));
      }
      final user = UserModel.fromJson(response);
      await _saveUserLocally(credential.user!.uid, user);
      final garden = response["garden"] as List<dynamic>? ?? [];
      if (garden.isNotEmpty) {
        await _restoreReminders(garden);
      }
      return const Right(unit);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  /// Re-creates the garden's watering reminders on this device after login.
  ///
  /// Each entry gets the plant `id` (used as the storage key) and
  /// `common_name` (used in the notification text). Plants without reminder
  /// data are skipped. Never throws: a failure here must not fail the login.
  Future<void> _restoreReminders(List<dynamic> garden) async {
    try {
      final ids = garden.whereType<int>().toList();
      final docs = await Future.wait(ids.map(
          (id) => _fireStore.collection('plant').doc(id.toString()).get()));

      final reminders = <Map<String, dynamic>>[];
      for (var i = 0; i < docs.length; i++) {
        final plant = docs[i].data();
        final notification = plant?['notification'];
        if (notification is! Map) continue;
        reminders.add({
          ...Map<String, dynamic>.from(notification),
          'id': ids[i],
          'common_name': plant?['common_name'],
        });
      }
      await _notificationService.addPlantReminders(reminders);
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not restore plant reminders');
    }
  }

  @override
  Future<Either<Failure, Unit>> signUpWithEmailAndPassword(
      {required String password, required UserModel user, File? image}) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: user.email!,
        password: password,
      );
      if (image != null) {
        // After sign-up, so storage.rules see the new user as the owner.
        user.image = await _apiService.uploadProfileImage(
            userId: userCredential.user!.uid, image: image);
      }
      // One write with the full document (profile + empty lists).
      await _addUserCloud(user: user);
      await _saveUserLocally(userCredential.user!.uid, user);
      return const Right(unit);
    } catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _firebaseAuth.signOut();
      await _ensureGoogleInitialized();
      await _googleSignIn.signOut();
      return const Right(unit);
    } catch (e) {
      return Left(mapExceptionToFailure(e, fallbackMessage: 'Logout failed'));
    } finally {
      // Always clear local state, even if a remote sign-out failed.
      await _clearLocalSession();
    }
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      return const Right(unit);
    } catch (e) {
      return Left(mapExceptionToFailure(e,
          fallbackMessage: 'Could not send the reset email'));
    }
  }

  @override
  Future<bool> restoreSession() async {
    // First event = the persisted session (or null), once Firebase restored it.
    final user = await _firebaseAuth.authStateChanges().first;

    if (user == null) {
      // Firebase has no session (signed out elsewhere, token revoked, or an
      // old install whose logout only cleared local data): drop stale data.
      if (_storageService.getId() != null) await _clearLocalSession();
      return false;
    }

    // Keep the local id in sync with the real Firebase user.
    if (_storageService.getId() != user.uid) {
      await _storageService.setId(user.uid);
      if (_storageService.getUser() == null) {
        await _refreshLocalUser(user.uid);
      }
    }
    return true;
  }

  /// Best effort: the profile screen copes with a missing local user.
  Future<void> _refreshLocalUser(String uid) async {
    try {
      final data = (await _fireStore.collection('users').doc(uid).get()).data();
      if (data != null) await _storageService.setUser(UserModel.fromJson(data));
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not refresh local user');
    }
  }
}
