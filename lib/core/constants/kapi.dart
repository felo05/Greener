import 'package:flutter_dotenv/flutter_dotenv.dart';

class KApi {
  static String geminiKey = dotenv.env['GEMINI_API_KEY']!;
  static String get perenualBaseUrl => dotenv.env['PERENUAL_API_BASE_URL']!;
  static String get perenualApiKey => dotenv.env['PERENUAL_API_KEY']!;
  static String get species => dotenv.env['PERENUAL_SPECIES_ENDPOINT']!;
  static String get speciesList => dotenv.env['PERENUAL_SPECIES_LIST_ENDPOINT']!;
  static String get details => dotenv.env['PERENUAL_DETAILS_ENDPOINT']!;
  static String get disease => dotenv.env['PERENUAL_DISEASE_ENDPOINT']!;
  static String get faq => dotenv.env['PERENUAL_FAQ_ENDPOINT']!;
}
