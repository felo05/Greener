import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Languages the app ships, read from `assets/translations/<code>.json`.
abstract final class AppLocales {
  static const english = Locale('en');
  static const arabic = Locale('ar');

  static const List<Locale> supported = [english, arabic];
  static const String path = 'assets/translations';

  /// Each language's name in that language, as language pickers show it.
  static String nativeName(Locale locale) => switch (locale.languageCode) {
        'ar' => 'العربية',
        _ => 'English',
      };
}

/// Shows a failure message in the current language.
///
/// Messages the app makes itself are translation keys under `errors.`
/// (see `Failure`). Messages that come from a server are shown as they are.
String trMessage(String message) =>
    message.startsWith('errors.') ? message.tr() : message;

/// Rebuilds every widget, so screens already on the stack switch language.
///
/// `'key'.tr()` doesn't make a widget depend on the locale, so only widgets
/// built after a language change would otherwise pick it up. Unlike giving
/// MaterialApp a new key, this keeps the navigation stack and all state.
void rebuildAllWidgets() {
  void rebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(rebuild);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
}
