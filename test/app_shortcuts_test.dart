import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/app_shortcuts_service/app_shortcuts_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quick_actions/quick_actions.dart';

import 'helpers/translations.dart';

class _MockQuickActions extends Mock implements QuickActions {}

void main() {
  late _MockQuickActions quickActions;
  late AppShortcutsService service;
  late QuickActionHandler handler;

  setUpAll(loadTranslations);

  setUp(() {
    quickActions = _MockQuickActions();
    when(() => quickActions.initialize(any())).thenAnswer((inv) async {
      handler = inv.positionalArguments.first as QuickActionHandler;
    });
    when(() => quickActions.setShortcutItems(any())).thenAnswer((_) async {});
    service = AppShortcutsService(quickActions);
  });

  test('registers every shortcut with a translated label and an icon',
      () async {
    await service.updateShortcuts();

    final items = verify(() => quickActions.setShortcutItems(captureAny()))
        .captured
        .single as List<ShortcutItem>;
    expect(items.map((i) => i.type),
        ['diagnose', 'search', 'garden', 'favorites']);
    expect(items.first.localizedTitle, 'Diagnose a plant');
    expect(items.every((i) => i.icon!.startsWith('ic_shortcut_')), isTrue);
  });

  test('a picked shortcut waits until it is taken, once', () async {
    await service.initialize();

    handler('garden');

    expect(service.pending.value, AppShortcut.garden);
    expect(service.take(), AppShortcut.garden);
    expect(service.take(), isNull);
  });

  test('ignores unknown shortcut types', () async {
    await service.initialize();

    handler('from-an-old-version');

    expect(service.pending.value, isNull);
  });
}
