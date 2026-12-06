import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../interface/i_profile_image_storage.dart';
import '../utils/image_mime_type.dart';

/// Profile pictures in Firebase Storage under `users/{uid}/`.
///
/// storage.rules lets only the signed-in owner write there (images under
/// 5 MB), so uploads must happen after Firebase Auth has signed the user in.
class FirebaseProfileImageStorage implements IProfileImageStorage {
  FirebaseProfileImageStorage(this._storage);

  final FirebaseStorage _storage;

  @override
  Future<String> uploadProfileImage({
    required String userId,
    required File image,
  }) async {
    final contentType = await _contentType(image);
    // A new name per upload, so cached images of the old URL never go stale.
    final ref = _storage.ref(profileImagePath(
      userId,
      DateTime.now().millisecondsSinceEpoch,
      contentType,
    ));
    await ref.putFile(image, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  static Future<String> _contentType(File image) async {
    final header = <int>[];
    await for (final chunk in image.openRead(0, 12)) {
      header.addAll(chunk);
    }
    return imageMimeType(Uint8List.fromList(header));
  }

  static String profileImagePath(
          String userId, int timestamp, String contentType) =>
      'users/$userId/profile_$timestamp.${contentType.split('/').last}';
}
