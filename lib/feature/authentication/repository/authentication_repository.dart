import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:greener/feature/authentication/model/user_model.dart';

abstract class IAuthenticationRepository {
  Future<Either<String, String>> authenticateWithGoogle(BuildContext context);

  Future<String?> logInWithEmailAndPassword(String email, String password);

  Future<String?> signUpWithEmailAndPassword(
      {required UserModel user, required String password, File? image});
}
