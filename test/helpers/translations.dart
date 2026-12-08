import 'dart:convert';
import 'dart:io';
import 'dart:ui';

// Loads translations without the EasyLocalization widget, which reads its
// assets asynchronously and doesn't settle well in widget tests.
// ignore: implementation_imports
import 'package:easy_localization/src/localization.dart';
// ignore: implementation_imports
import 'package:easy_localization/src/translations.dart';

/// Makes `'key'.tr()` return the app's English text in tests.
void loadTranslations([String languageCode = 'en']) {
  final file = File('assets/translations/$languageCode.json');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  Localization.load(Locale(languageCode), translations: Translations(json));
}
