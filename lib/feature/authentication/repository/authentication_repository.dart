import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:greener/feature/authentication/model/user_model.dart';

import '../../../core/utils/failure.dart';

abstract class IAuthenticationRepository {
  /// Signs in with Google. On success returns the user's display name
  /// (may be empty). Navigation is the caller's job.
  Future<Either<Failure, String>> authenticateWithGoogle();

  Future<Either<Failure, Unit>> logInWithEmailAndPassword(
      String email, String password);

  Future<Either<Failure, Unit>> signUpWithEmailAndPassword(
      {required UserModel user, required String password, File? image});

  /// Signs out of Firebase and Google and clears local user data and reminders.
  Future<Either<Failure, Unit>> logout();

  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email);

  /// Decides at startup whether a user is logged in, using Firebase Auth's
  /// persisted session as the source of truth (not the locally stored id).
  /// Clears stale local data when Firebase has no session.
  Future<bool> restoreSession();

  /// Emits whenever no user is signed in any more: after [logout], and also
  /// when Firebase ends the session itself (e.g. the account was disabled).
  /// Also emits once on listen if nobody is signed in.
  Stream<void> get signedOut;
}
