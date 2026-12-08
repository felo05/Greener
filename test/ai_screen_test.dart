import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/ai_service/i_ai_service.dart';
import 'package:greener/feature/ai/view/ai_screen.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/translations.dart';

class _MockAi extends Mock implements IAiService {}

Future<void> _pumpAiScreen(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ScreenUtilInit(
    designSize: const Size(360, 640),
    builder: (_, __) => MaterialApp(home: AiScreen(aiService: _MockAi())),
  ));
}

void main() {
  setUpAll(loadTranslations);

  testWidgets('the AI tab offers diagnosis and identification', (tester) async {
    await _pumpAiScreen(tester);

    expect(find.text('Greener AI'), findsOneWidget);
    expect(find.text('Diagnose a plant'), findsOneWidget);
    expect(find.text('Identify a plant'), findsOneWidget);
  });

  testWidgets('each feature asks for a camera or gallery photo',
      (tester) async {
    await _pumpAiScreen(tester);

    for (final feature in ['Diagnose a plant', 'Identify a plant']) {
      await tester.tap(find.text(feature));
      await tester.pumpAndSettle();
      expect(find.text('Take a Photo'), findsOneWidget);
      expect(find.text('Choose from Gallery'), findsOneWidget);

      // Closing the sheet without a choice sends nothing.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Take a Photo'), findsNothing);
    }
  });
}
