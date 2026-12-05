/// App configuration. Everything here is public by design and safe to ship:
///
/// - Supabase URL / anon key: data is protected by Row Level Security and
///   storage policies, not by hiding the key.
/// - Google OAuth client IDs are identifiers, not secrets.
/// - The Perenual API key is NOT here: it's read at runtime from the
///   Firestore document [perenualKeyDoc] (field [perenualKeyField]), which
///   only signed-in users can read (see firestore.rules).
abstract final class KApi {
  // Supabase
  static const String supabaseUrl = 'https://vbagahybewywqhjhdbro.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZiYWdhaHliZXd5d3FoamhkYnJvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM4NjY5MzIsImV4cCI6MjA1OTQ0MjkzMn0.3RohNY0nYkkwQZ8F8iNlHjMUTabfYtRrrlTTl0NZG-0';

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
