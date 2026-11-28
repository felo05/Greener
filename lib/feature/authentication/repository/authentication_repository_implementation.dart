import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/interface/i_storage_service.dart';
import '../../home/main_screen.dart';
import '../model/user_model.dart';

class AuthenticationRepository implements IAuthenticationRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;
  final IStorageService storageService;

  AuthenticationRepository(this.storageService);
  Future<void> _saveUserLocally(String id, UserModel user) async {
    storageService.setId(id);
    storageService.setUser(user);
  }

  Future<String?> _addUserCloud({required UserModel user}) async {
    try {
      await _fireStore
          .collection('users')
          .doc(_firebaseAuth.currentUser?.uid)
          .set({
        'name': user.name,
        'email': user.email,
        "image": user.image,
        "favorite": [],
        "garden": [],
      });
    } catch (e) {
      return e.toString();
    }
    return null;
  }

  @override
  Future<Either<String, String>> authenticateWithGoogle(
      BuildContext context) async {
    try {
      final googleSignIn = GoogleSignIn(
        scopes: [
          'email',
          'https://www.googleapis.com/auth/userinfo.profile',
        ],
        clientId: Platform.isIOS
            ? 'YOUR_IOS_CLIENT_ID.apps.googleusercontent.com'
            : null,
        serverClientId:
            '77229799225-fvl3m117bv8qnq58qal2n3tsptetqsqg.apps.googleusercontent.com',
      );

      await googleSignIn.signOut();
      final googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        return const Right('Sign-in cancelled by user');
      }

      final googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null) {
        return const Right('No ID token received from Google');
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        return const Right('authentication failed');
      }

      if (!userCredential.additionalUserInfo!.isNewUser) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (!doc.exists) {
          return const Right('User document not found');
        }

        final userData = doc.data();
        if (userData == null) {
          return const Right('User data is null');
        }

        final userModel = UserModel.fromJson(userData);
        await _saveUserLocally(user.uid, userModel);

        final garden = userData["garden"] as List<dynamic>?;
        if (garden != null && garden.isNotEmpty) {
          _getNotificationData(garden);
        }
      } else {
        final newUser = UserModel(
          email: googleUser.email,
          name: googleUser.displayName ?? 'User',
          image: googleUser.photoUrl,
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set(newUser.toJson());

        await _saveUserLocally(user.uid, newUser);
      }

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const MainScreen()));
      return Left(user.displayName ?? "");
    } catch (e) {
      return Right('Authentication error: ${e.toString()}');
    }
  }

  @override
  Future<String?> logInWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential credential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);
      final response =
          (await _fireStore.collection('users').doc(credential.user?.uid).get())
              .data();
      UserModel user = UserModel.fromJson(response!);
      await _saveUserLocally(credential.user!.uid, user);
      List<dynamic> garden = response["garden"];
      if (garden.isNotEmpty) {
        _getNotificationData(garden);
      }
    } catch (e) {
      return e.toString();
    }
    return null;
  }

  void _getNotificationData(List<dynamic> garden) async {
    for (int id in garden) {
      final response =
          (await _fireStore.collection('plant').doc(id.toString()).get())
              .data()?["notification"];
      storageService.addNotificationData(response);
    }
  }

  @override
  Future<String?> signUpWithEmailAndPassword(
      {required String password, required UserModel user, File? image}) async {
    try {
      UserCredential userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: user.email!,
        password: password,
      );
      if (image != null) {
        String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        await Supabase.instance.client.storage
            .from('greener')
            .upload(fileName, image);
        user.image = Supabase.instance.client.storage
            .from('greener')
            .getPublicUrl(fileName);
      }
      await _fireStore
          .collection('users')
          .doc(userCredential.user?.uid)
          .set(user.toJson());
      await _addUserCloud(user: user);
      await _saveUserLocally(userCredential.user!.uid, user);
    } catch (e) {
      return e.toString();
    }
    return null;
  }
}
