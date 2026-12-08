import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/constants/kapi.dart';
import '../../../core/utils/failure.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/notification_service/i_notification_service.dart';
import '../../../core/services/api_service/i_api_service.dart';
import '../../../core/services/storage_service/i_storage_service.dart';
import '../model/user_model.dart';
import '../../plant_collection/model/plant_collection.dart';
import '../../../core/services/crashlytics_service/report_failure.dart';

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

  /// Every sign-up path writes the same profile shape. Favorites and garden
  /// are subcollections, created on first use.
  Future<void> _createUserDocument(String uid, UserModel user) =>
      _users.doc(uid).set(user.toJson());

  CollectionReference<Map<String, dynamic>> get _users =>
      _fireStore.collection(FirestorePaths.users);

  @override
  Future<Either<Failure, String>> authenticateWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      await _googleSignIn.signOut();

      final GoogleSignInAccount googleUser;
      try {
        googleUser = await _googleSignIn.authenticate();
      } on GoogleSignInException catch (e, stack) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          return const Left(CancelledFailure('errors.sign_in_cancelled'));
        }
        await _crashlytics.recordNonFatal(e, stack,
            reason: 'Google sign-in failed (${e.code.name})');
        return Left(AuthFailure(e.description ?? e.code.name));
      }

      final googleAuth = googleUser.authentication;
      if (googleAuth.idToken == null) {
        return const Left(AuthFailure('errors.no_google_token'));
      }

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        return const Left(AuthFailure('errors.auth_failed'));
      }

      if (!(userCredential.additionalUserInfo?.isNewUser ?? false)) {
        final doc = await _users.doc(user.uid).get();
        final userData = doc.data();
        if (!doc.exists || userData == null) {
          return const Left(AuthFailure('errors.user_doc_not_found'));
        }

        await _saveUserLocally(user.uid, UserModel.fromJson(userData));
      } else {
        final newUser = UserModel(
          email: googleUser.email,
          name: googleUser.displayName ?? 'User',
          image: googleUser.photoUrl,
        );

        await _createUserDocument(user.uid, newUser);
        await _saveUserLocally(user.uid, newUser);
      }

      return Right(user.displayName ?? '');
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Google sign-in failed',
          fallbackMessage: 'errors.auth_failed'));
    }
  }

  @override
  Future<Either<Failure, Unit>> logInWithEmailAndPassword(
      String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
          email: email, password: password);
      final response = (await _users.doc(credential.user?.uid).get()).data();
      if (response == null) {
        return const Left(AuthFailure('errors.user_data_not_found'));
      }
      await _saveUserLocally(
          credential.user!.uid, UserModel.fromJson(response));
      // Watering reminders are restored when the garden loads.
      return const Right(unit);
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Email log-in failed'));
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
      await _createUserDocument(userCredential.user!.uid, user);
      await _saveUserLocally(userCredential.user!.uid, user);
      return const Right(unit);
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Email sign-up failed'));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _firebaseAuth.signOut();
      await _ensureGoogleInitialized();
      await _googleSignIn.signOut();
      return const Right(unit);
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Logout failed', fallbackMessage: 'errors.logout_failed'));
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
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Password reset email failed',
          fallbackMessage: 'errors.reset_email_failed'));
    }
  }

  @override
  bool get deleteNeedsPassword =>
      _firebaseAuth.currentUser?.providerData
          .any((info) => info.providerId == EmailAuthProvider.PROVIDER_ID) ??
      false;

  @override
  Future<Either<Failure, Unit>> deleteAccount({String? password}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return const Left(AuthFailure('errors.not_logged_in'));
    try {
      final failure = await _reauthenticate(user, password);
      if (failure != null) return Left(failure);
      // Data first: once the account is gone, the rules refuse these writes.
      await _deleteUserData(user.uid);
      await user.delete();
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Account deletion failed',
          fallbackMessage: 'errors.delete_account_failed'));
    }
    try {
      await _ensureGoogleInitialized();
      await _googleSignIn.signOut();
    } catch (_) {
      // The account is already gone; a stale Google session is harmless.
    }
    await _clearLocalSession();
    await _storageService.setSearchHistory(const []);
    return const Right(unit);
  }

  /// Signs the user in again, as Firebase requires before a deletion.
  /// Returns a failure for a missing password or a cancelled Google sign-in.
  Future<Failure?> _reauthenticate(User user, String? password) async {
    if (deleteNeedsPassword) {
      final email = user.email;
      if (email == null || password == null || password.isEmpty) {
        return const AuthFailure('errors.wrong_password');
      }
      await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: email, password: password));
      return null;
    }

    await _ensureGoogleInitialized();
    final GoogleSignInAccount account;
    try {
      account = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const CancelledFailure('errors.sign_in_cancelled');
      }
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) return const AuthFailure('errors.no_google_token');
    await user.reauthenticateWithCredential(
        GoogleAuthProvider.credential(idToken: idToken));
    return null;
  }

  /// The profile document, every favorites and garden entry, and the
  /// profile picture. The shared `plant/` care schedules aren't personal and
  /// stay.
  Future<void> _deleteUserData(String uid) async {
    final userDoc = _users.doc(uid);
    final image = (await userDoc.get()).data()?['image'];

    final refs = <DocumentReference<Map<String, dynamic>>>[];
    for (final collection in PlantCollection.values) {
      final entries = await userDoc.collection(collection.path).get();
      refs.addAll(entries.docs.map((doc) => doc.reference));
    }
    refs.add(userDoc);
    // A batch takes at most 500 writes.
    for (var i = 0; i < refs.length; i += 500) {
      final batch = _fireStore.batch();
      for (final ref in refs.skip(i).take(500)) {
        batch.delete(ref);
      }
      await batch.commit();
    }

    if (image is String) {
      try {
        await _apiService.deleteProfileImage(userId: uid, imageUrl: image);
      } catch (e, stack) {
        // Not worth keeping the account for: the file is unreachable
        // without the profile that linked to it.
        await _crashlytics.recordNonFatal(e, stack,
            reason: 'Could not delete the profile picture');
      }
    }
  }

  @override
  Stream<void> get signedOut => _firebaseAuth
      .authStateChanges()
      .where((user) => user == null)
      .map((_) {});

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
      final data = (await _users.doc(uid).get()).data();
      if (data != null) await _storageService.setUser(UserModel.fromJson(data));
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not refresh local user');
    }
  }
}
