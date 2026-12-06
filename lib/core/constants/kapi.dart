/// App configuration. Everything here is public by design and safe to ship:
///
/// - Google OAuth client IDs are identifiers, not secrets.
/// - The Perenual API key is NOT here: it's read at runtime from the
///   Firestore document [perenualKeyDoc] (field [perenualKeyField]), which
///   only signed-in users can read (see firestore.rules).
abstract final class KApi {
  // Perenual
  static const String perenualBaseUrl = 'https://perenual.com/api/';
  static const String perenualKeyDoc = 'config/perenual';
  static const String perenualKeyField = 'apiKey';
  static const String species = 'species';
  static const String speciesList = 'species-list';
  static const String details = 'details';
  static const String disease = 'pest-disease-list';
  static const String faq = 'article-faq-list';

  /// Web OAuth client ID used by Google Sign-In to issue ID tokens.
  static const String googleServerClientId =
      '77229799225-fvl3m117bv8qnq58qal2n3tsptetqsqg.apps.googleusercontent.com';

  /// iOS OAuth client ID. When null, google_sign_in falls back to
  /// `GIDClientID` in ios/Runner/Info.plist.
  static const String? googleIosClientId = null;
}
