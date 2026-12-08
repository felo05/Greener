import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/connectivity_service/connectivity_cubit.dart';
import 'package:greener/core/services/connectivity_service/i_connectivity_service.dart';
import 'package:greener/core/widgets/connectivity_banner.dart';
import 'package:greener/core/widgets/p_circular_button.dart';
import 'package:greener/core/widgets/p_error_view.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/translations.dart';

class _FakeConnectivity implements IConnectivityService {
  _FakeConnectivity({this.online = true});

  bool online;
  final _changes = StreamController<bool>.broadcast();

  void set(bool value) {
    online = value;
    _changes.add(value);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onStatusChange => _changes.stream;
}

void main() {
  setUpAll(loadTranslations);

  group('ConnectivityCubit', () {
    test('starts online, then follows the device', () async {
      final service = _FakeConnectivity(online: false);
      final cubit = ConnectivityCubit(service);
      expect(cubit.state, isTrue);

      await cubit.start();
      expect(cubit.state, isFalse);

      service.set(true);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isTrue);
      await cubit.close();
    });

    test('does not emit repeated values', () async {
      final service = _FakeConnectivity();
      final cubit = ConnectivityCubit(service);
      await cubit.start();
      final states = <bool>[];
      final sub = cubit.stream.listen(states.add);

      service
        ..set(true)
        ..set(false)
        ..set(false);
      await Future<void>.delayed(Duration.zero);

      expect(states, [false]);
      await sub.cancel();
      await cubit.close();
    });
  });

  Future<ConnectivityCubit> pump(
      WidgetTester tester, _FakeConnectivity service, Widget child) async {
    final cubit = ConnectivityCubit(service);
    await cubit.start();
    addTearDown(cubit.close);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BlocProvider.value(
      value: cubit,
      child: ScreenUtilInit(
        designSize: const Size(360, 640),
        builder: (_, __) => MaterialApp(
          builder: (context, app) => ConnectivityBanner(child: app!),
          home: Scaffold(body: Center(child: child)),
        ),
      ),
    ));
    return cubit;
  }

  group('ConnectivityBanner', () {
    testWidgets('shows while offline, then "Back online" briefly',
        (tester) async {
      final service = _FakeConnectivity();
      await pump(tester, service, const SizedBox());
      expect(find.textContaining("You're offline"), findsNothing);

      service.set(false);
      await tester.pumpAndSettle();
      expect(find.textContaining("You're offline"), findsOneWidget);

      service.set(true);
      await tester.pump(); // stream event reaches the cubit
      await tester.pump(); // banner rebuilds
      expect(find.text('Back online'), findsOneWidget);

      await tester.pump(ConnectivityBanner.backOnlineDuration);
      await tester.pumpAndSettle();
      expect(find.text('Back online'), findsNothing);
    });
  });

  group('PErrorView', () {
    testWidgets('shows the message while online', (tester) async {
      await pump(tester, _FakeConnectivity(),
          PErrorView(message: 'Server error', onRetry: () {}));

      expect(find.text('Server error'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off), findsNothing);
    });

    testWidgets('says offline, and retries when the connection returns',
        (tester) async {
      var retries = 0;
      final service = _FakeConnectivity(online: false);
      await pump(tester, service,
          PErrorView(message: 'Server error', onRetry: () => retries++));
      await tester.pumpAndSettle();

      expect(find.text("You're offline"), findsOneWidget);
      expect(find.text('Server error'), findsNothing);

      service.set(true);
      await tester.pump();
      expect(retries, 1);
      await tester.pumpAndSettle(ConnectivityBanner.backOnlineDuration);
    });
  });

  testWidgets('PCircularButton exposes its semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
        tester,
        _FakeConnectivity(),
        PCircularButton(
            onPressed: () {}, imageName: 'refresh', semanticLabel: 'Refresh'));

    expect(find.bySemanticsLabel('Refresh'), findsOneWidget);
    handle.dispose();
  });
}
