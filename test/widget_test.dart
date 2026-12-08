import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_checkbox.dart';
import 'package:greener/core/widgets/p_chip.dart';
import 'package:greener/core/widgets/p_expandable_text.dart';
import 'package:greener/core/widgets/p_switch.dart';
import 'package:greener/core/widgets/p_textfield.dart';

import 'helpers/translations.dart';

/// Hosts a shared widget the way the app does: inside ScreenUtil (several
/// P* widgets size with .w/.h/.r) and a Material scaffold.
Future<void> pumpHosted(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ScreenUtilInit(
    designSize: const Size(360, 640),
    builder: (_, __) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  ));
}

void main() {
  setUpAll(loadTranslations);

  group('PButton', () {
    testWidgets('locks after a tap so a double tap only fires once',
        (tester) async {
      var taps = 0;
      await pumpHosted(tester, PButton(title: 'Save', onPressed: () => taps++));

      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(taps, 1);

      // Unlocks after its cool-down.
      await tester.pump(const Duration(seconds: 3));
      await tester.tap(find.text('Save'));
      expect(taps, 2);
    });

    testWidgets('disableSingleTap lets every tap through', (tester) async {
      var taps = 0;
      await pumpHosted(
          tester,
          PButton(
              title: 'Add', disableSingleTap: true, onPressed: () => taps++));

      await tester.tap(find.text('Add'));
      await tester.tap(find.text('Add'));
      expect(taps, 2);
    });

    testWidgets('ignores taps while disabled', (tester) async {
      var taps = 0;
      await pumpHosted(tester,
          PButton(title: 'Save', isDisabled: true, onPressed: () => taps++));

      await tester.tap(find.text('Save'));
      expect(taps, 0);
    });

    testWidgets('shows a spinner instead of the title while loading',
        (tester) async {
      var taps = 0;
      await pumpHosted(tester,
          PButton(title: 'Save', isLoading: true, onPressed: () => taps++));

      expect(find.text('Save'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(PButton));
      expect(taps, 0);
    });
  });

  group('PTextField', () {
    bool obscured(WidgetTester tester) =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;

    testWidgets('the eye button shows and hides a password', (tester) async {
      await pumpHosted(
          tester, const PTextField(hintText: 'Password', isObscured: true));

      expect(obscured(tester), isTrue);
      await tester.tap(find.byType(IconButton));
      await tester.pump();
      expect(obscured(tester), isFalse);
      await tester.tap(find.byType(IconButton));
      await tester.pump();
      expect(obscured(tester), isTrue);
    });

    testWidgets('reports each change through feedback', (tester) async {
      final values = <String?>[];
      await pumpHosted(
          tester, PTextField(hintText: 'Name', feedback: values.add));

      await tester.enterText(find.byType(TextFormField), 'Fern');
      expect(values, ['Fern']);
    });

    testWidgets("is validated by the screen's own Form", (tester) async {
      final formKey = GlobalKey<FormState>();
      await pumpHosted(
        tester,
        Form(
          key: formKey,
          child: PTextField(
            hintText: 'Email',
            validator: (v) => (v ?? '').contains('@') ? null : 'Invalid email',
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Invalid email'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'a@b.co');
      await tester.pump();
      expect(formKey.currentState!.validate(), isTrue);
    });

    testWidgets('shows its own error line when shouldUseValidator is off',
        (tester) async {
      await pumpHosted(
        tester,
        PTextField(
          hintText: 'Code',
          shouldUseValidator: false,
          validator: (v) => (v ?? '').length < 4 ? 'Too short' : null,
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'ab');
      await tester.pump();
      expect(find.text('Too short'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'abcd');
      await tester.pump();
      expect(find.text('Too short'), findsNothing);
    });
  });

  group('PSwitch', () {
    testWidgets('a tap asks for the opposite value', (tester) async {
      final changes = <bool>[];
      await pumpHosted(tester, PSwitch(value: false, onChanged: changes.add));

      await tester.tap(find.byType(PSwitch));
      expect(changes, [true]);
    });

    testWidgets('ignores taps while disabled', (tester) async {
      final changes = <bool>[];
      await pumpHosted(
          tester, PSwitch(value: true, disabled: true, onChanged: changes.add));

      await tester.tap(find.byType(PSwitch));
      expect(changes, isEmpty);
    });

    testWidgets('shows its title and description', (tester) async {
      await pumpHosted(
        tester,
        PSwitch(
          value: true,
          onChanged: (_) {},
          title: 'Watering reminders',
          description: 'Daily at 9am',
        ),
      );

      expect(find.text('Watering reminders'), findsOneWidget);
      expect(find.text('Daily at 9am'), findsOneWidget);
    });
  });

  group('BaseCheckbox', () {
    testWidgets('calls onTap unless disabled', (tester) async {
      var taps = 0;
      await pumpHosted(tester,
          BaseCheckbox(state: CheckboxState.unchecked, onTap: () => taps++));
      await tester.tap(find.byType(BaseCheckbox));
      expect(taps, 1);

      await pumpHosted(
        tester,
        BaseCheckbox(
            state: CheckboxState.checked,
            isDisabled: true,
            onTap: () => taps++),
      );
      await tester.tap(find.byType(BaseCheckbox));
      expect(taps, 1);
    });

    testWidgets('shows a dash when indeterminate', (tester) async {
      await pumpHosted(
          tester, const BaseCheckbox(state: CheckboxState.indeterminate));
      expect(find.byIcon(Icons.remove), findsOneWidget);
    });
  });

  group('PChip', () {
    testWidgets('only shows a close button when it can be deleted',
        (tester) async {
      await pumpHosted(tester, const PChip(id: 1, name: 'Indoor'));
      expect(find.text('Indoor'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);

      var deleted = false;
      await pumpHosted(
          tester, PChip(id: 1, name: 'Indoor', onDelete: () => deleted = true));
      await tester.tap(find.byIcon(Icons.close));
      expect(deleted, isTrue);
    });
  });

  group('PExpandableText', () {
    const style = TextStyle(fontSize: 14);

    String visibleText(WidgetTester tester) => tester
        .widget<RichText>(find.descendant(
            of: find.byType(PExpandableText), matching: find.byType(RichText)))
        .text
        .toPlainText();

    testWidgets('short text has no toggle', (tester) async {
      await pumpHosted(
        tester,
        const PExpandableText(
            text: 'Water weekly.', textStyle: style, linkColor: Colors.green),
      );

      expect(visibleText(tester), 'Water weekly.');
    });

    testWidgets('long text is cut with Show more and expands on tap',
        (tester) async {
      final text = List.filled(60, 'Keep the soil moist.').join(' ');
      await pumpHosted(
        tester,
        SizedBox(
          width: 300,
          child: PExpandableText(
              text: text,
              textStyle: style,
              maxLines: 2,
              linkColor: Colors.green),
        ),
      );

      final collapsed = visibleText(tester);
      expect(collapsed, endsWith('… Show more'));
      expect(collapsed.length, lessThan(text.length));

      await tester.tapOnText(find.textRange.ofSubstring('Show more'));
      await tester.pump();

      final expanded = visibleText(tester);
      expect(expanded, startsWith(text));
      expect(expanded, endsWith('Show less'));
    });
  });
}
