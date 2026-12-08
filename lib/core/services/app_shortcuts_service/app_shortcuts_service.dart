import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

/// Shortcuts shown when the app icon is long-pressed.
enum AppShortcut {
  diagnose(title: 'shortcuts.diagnose', icon: 'ic_shortcut_diagnose'),
  search(title: 'shortcuts.search', icon: 'ic_shortcut_search'),
  garden(title: 'shortcuts.garden', icon: 'ic_shortcut_garden'),
  favorites(title: 'shortcuts.favorites', icon: 'ic_shortcut_favorites');

  const AppShortcut({required this.title, required this.icon});

  /// Translation key of the label.
  final String title;

  /// Android drawable (`android/app/src/main/res/drawable`).
  final String icon;

  static AppShortcut? fromType(String type) =>
      values.where((s) => s.name == type).firstOrNull;
}

/// Registers the app shortcuts and holds the one the user picked until the
/// main screen can open it.
///
/// A shortcut can arrive before anyone is signed in (cold start, or the
/// login screen is showing). It waits in [pending] and the main screen
/// opens it once it's on screen; if the app is already there, right away.
class AppShortcutsService {
  AppShortcutsService(this._quickActions);

  final QuickActions _quickActions;

  /// The shortcut still to open, or null. The main screen clears it.
  final ValueNotifier<AppShortcut?> pending = ValueNotifier(null);

  /// Starts listening. Call once at startup, so a shortcut that launched the
  /// app isn't missed.
  Future<void> initialize() => _quickActions.initialize((type) {
        final shortcut = AppShortcut.fromType(type);
        if (shortcut != null) pending.value = shortcut;
      });

  /// (Re)sets the shortcuts with labels in the app's language.
  Future<void> updateShortcuts() => _quickActions.setShortcutItems([
        for (final shortcut in AppShortcut.values)
          ShortcutItem(
            type: shortcut.name,
            localizedTitle: shortcut.title.tr(),
            icon: shortcut.icon,
          ),
      ]);

  /// Returns and clears [pending].
  AppShortcut? take() {
    final shortcut = pending.value;
    pending.value = null;
    return shortcut;
  }
}
