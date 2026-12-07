/// Firestore collection and field names, kept in one place so the code and
/// `firestore.rules` stay in step.
///
/// ```
/// users/{uid}                        profile: name, email, image
/// users/{uid}/favorites/{plantId}    PlantData + added_at
/// users/{uid}/garden/{plantId}       PlantData + added_at (with its care schedule)
/// plant/{plantId}                    shared cache of the AI care schedule
/// ```
abstract final class FirestorePaths {
  static const String users = 'users';

  /// Shared by all users. Written once per plant, never updated (see rules).
  static const String plants = 'plant';

  /// Server timestamp on every favorites / garden entry; lists sort by it.
  static const String addedAt = 'added_at';
}
