import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_max_width.dart';

void main() {
  group('PWindowSize', () {
    test('splits at the Material breakpoints', () {
      expect(PWindowSize.fromWidth(360), PWindowSize.compact);
      expect(PWindowSize.fromWidth(599), PWindowSize.compact);
      expect(PWindowSize.fromWidth(600), PWindowSize.medium);
      expect(PWindowSize.fromWidth(839), PWindowSize.medium);
      expect(PWindowSize.fromWidth(840), PWindowSize.expanded);
    });
  });

  group('PDeviceType.cardColumns', () {
    test('one column on phones, more on wider windows, at most four', () {
      expect(PDeviceType.cardColumns(360), 1);
      expect(PDeviceType.cardColumns(700), 2);
      expect(PDeviceType.cardColumns(1100), 3);
      expect(PDeviceType.cardColumns(3000), 4);
      expect(PDeviceType.cardColumns(0), 1);
    });
  });

  group('PDeviceType.designSizeFor', () {
    double scaleW(Size screen) =>
        screen.width / PDeviceType.designSizeFor(screen).width;
    double scaleH(Size screen) =>
        screen.height / PDeviceType.designSizeFor(screen).height;

    test('keeps the design scale on the design device', () {
      const screen = Size(360, 640);
      expect(scaleW(screen), closeTo(1, 1e-9));
      expect(scaleH(screen), closeTo(1, 1e-9));
    });

    test('caps the scale on tablets', () {
      const tablet = Size(800, 1280);
      expect(scaleW(tablet), closeTo(PDeviceType.maxScale, 1e-9));
      expect(scaleH(tablet), closeTo(PDeviceType.maxScale, 1e-9));
    });

    test('stops heights collapsing in phone landscape', () {
      const landscape = Size(800, 360);
      expect(scaleH(landscape), closeTo(PDeviceType.minScale, 1e-9));
    });

    test('falls back to the base size before the window has a size', () {
      expect(PDeviceType.designSizeFor(Size.zero), PDeviceType.baseDesignSize);
    });
  });

  group('PMaxWidthBox', () {
    Future<Size> childSize(WidgetTester tester, Size screen) async {
      tester.view.physicalSize = screen;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const key = Key('child');
      await tester.pumpWidget(const MaterialApp(
        home: PMaxWidthBox(
          maxWidth: 480,
          child: SizedBox.expand(key: key),
        ),
      ));
      return tester.getSize(find.byKey(key));
    }

    testWidgets('leaves phones edge to edge', (tester) async {
      expect(
          await childSize(tester, const Size(360, 640)), const Size(360, 640));
    });

    testWidgets('caps the width but keeps the full height on tablets',
        (tester) async {
      expect(
          await childSize(tester, const Size(1000, 800)), const Size(480, 800));
    });
  });

  group('PFillScrollView', () {
    Widget page() => const MaterialApp(
          home: Scaffold(
            body: PFillScrollView(
              child: Column(
                children: [
                  SizedBox(height: 300, child: Placeholder()),
                  Spacer(),
                  SizedBox(key: Key('bottom'), height: 100),
                ],
              ),
            ),
          ),
        );

    testWidgets('pins the bottom item to the bottom when there is room',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(page());
      expect(tester.getBottomLeft(find.byKey(const Key('bottom'))).dy, 640);
    });

    testWidgets('scrolls instead of overflowing in landscape', (tester) async {
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(page());
      expect(tester.takeException(), isNull);
      await tester.drag(
          find.byType(SingleChildScrollView), const Offset(0, -200));
      await tester.pump();
      expect(tester.getBottomLeft(find.byKey(const Key('bottom'))).dy, 360);
    });
  });
}
