import 'dart:io';

/// Stores profile pictures and returns a URL the app can display.
abstract class IProfileImageStorage {
  /// Uploads [image] as a profile picture of [userId] and returns its
  /// download URL. Throws on failure.
  Future<String> uploadProfileImage({
    required String userId,
    required File image,
  });
}
