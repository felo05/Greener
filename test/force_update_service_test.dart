import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/force_update_service/force_update_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'helpers/fake_crashlytics.dart';

class _MockRemoteConfig extends Mock implements FirebaseRemoteConfig {}

PackageInfo _info(String version) => PackageInfo(
    appName: 'Greener',
    packageName: 'com.example.greener',
    version: version,
    buildNumber: '1');

void main() {
  setUpAll(() {
    registerFallbackValue(RemoteConfigSettings(
        fetchTimeout: Duration.zero, minimumFetchInterval: Duration.zero));
  });

  group('compareVersions', () {
    test('compares each part numerically, not as text', () {
      expect(
          ForceUpdateService.compareVersions('1.9.0', '1.10.0'), lessThan(0));
      expect(ForceUpdateService.compareVersions('2.0.0', '1.99.99'),
          greaterThan(0));
      expect(ForceUpdateService.compareVersions('1.2.3', '1.2.3'), 0);
    });

    test('ignores build numbers and pads missing parts', () {
      expect(ForceUpdateService.compareVersions('1.2.3+45', '1.2.3'), 0);
      expect(ForceUpdateService.compareVersions('1.2', '1.2.0'), 0);
    });
  });

  group('isUpdateRequired', () {
    late _MockRemoteConfig config;
    late FakeCrashlytics crashlytics;

    ForceUpdateService service(String installed) => ForceUpdateService(
          config,
          crashlytics,
          packageInfo: () async => _info(installed),
          platform: TargetPlatform.android,
        );

    setUp(() {
      config = _MockRemoteConfig();
      crashlytics = FakeCrashlytics();
      when(() => config.setConfigSettings(any())).thenAnswer((_) async {});
      when(() => config.setDefaults(any())).thenAnswer((_) async {});
      when(() => config.fetchAndActivate()).thenAnswer((_) async => true);
      when(() => config.getBool('force_update_enabled')).thenReturn(true);
      when(() => config.getString('android_min_version')).thenReturn('1.2.0');
    });

    test('true when the installed version is below the minimum', () async {
      expect(await service('1.1.9').isUpdateRequired(), isTrue);
      expect(await service('1.2.0').isUpdateRequired(), isFalse);
    });

    test('false when the check is switched off', () async {
      when(() => config.getBool('force_update_enabled')).thenReturn(false);
      expect(await service('0.0.1').isUpdateRequired(), isFalse);
    });

    test('a malformed minimum falls back to 1.0.0 instead of blocking',
        () async {
      when(() => config.getString('android_min_version')).thenReturn('v2');
      expect(await service('1.0.0').isUpdateRequired(), isFalse);
    });

    test('a failed fetch lets the user in and is reported', () async {
      when(() => config.fetchAndActivate()).thenThrow(StateError('boom'));
      expect(await service('0.0.1').isUpdateRequired(), isFalse);
      expect(crashlytics.nonFatalReasons, hasLength(1));
    });
  });
}
