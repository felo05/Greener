import 'package:dartz/dartz.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/ai_service/i_ai_service.dart';
import 'package:greener/feature/ai/view/ai_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/translations.dart';

class _MockAi extends Mock implements IAiService {}

class _MockChat extends Mock implements IPlantChat {}

late _MockChat _chat;

Future<void> _pumpAiScreen(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final ai = _MockAi();
  _chat = _MockChat();
  when(() => ai.startPlantChat()).thenReturn(_chat);
  await tester.pumpWidget(ScreenUtilInit(
    designSize: const Size(360, 640),
    builder: (_, __) => MaterialApp(
      home: AiScreen(aiService: ai),
    ),
  ));
}

void main() {
  setUpAll(loadTranslations);

  testWidgets('starts with a welcome and the suggested prompts',
      (tester) async {
    await _pumpAiScreen(tester);

    expect(find.text('Ask me anything about plants'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Diagnose a plant'), findsOneWidget);
    // The rest of the row scrolls sideways into view.
    await tester.drag(find.byType(ActionChip).first, const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, 'Identify a plant'), findsOneWidget);
  });

  testWidgets('a photo chip asks for a camera or gallery photo',
      (tester) async {
    await _pumpAiScreen(tester);

    await tester.tap(find.widgetWithText(ActionChip, 'Diagnose a plant'));
    await tester.pumpAndSettle();

    expect(find.text('Take a Photo'), findsOneWidget);
    expect(find.text('Choose from Gallery'), findsOneWidget);
  });

  testWidgets('an off-topic question shows the plants-only reply',
      (tester) async {
    await _pumpAiScreen(tester);
    when(() => _chat.send(any(),
            image: any(named: 'image'),
            languageCode: any(named: 'languageCode')))
        .thenAnswer((_) async => const Right(PlantChatReply.offTopic()));

    await tester.enterText(find.byType(TextField), 'Who won the match?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Who won the match?'), findsOneWidget);
    expect(find.textContaining('I can only help with plants'), findsOneWidget);
  });
}
