import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../crashlytics_service/i_crashlytics_service.dart';
import 'i_force_update_service.dart';

class ForceUpdateService implements IForceUpdateService {
  ForceUpdateService(
    this._remoteConfig,
    this._crashlytics, {
    Future<PackageInfo> Function()? packageInfo,
    TargetPlatform? platform,
  })  : _packageInfo = packageInfo ?? PackageInfo.fromPlatform,
        _platformOverride = platform;

  final FirebaseRemoteConfig _remoteConfig;
  final ICrashlyticsService _crashlytics;
  final Future<PackageInfo> Function() _packageInfo;
  final TargetPlatform? _platformOverride;

  static const _enabledKey = 'force_update_enabled';
  static const _androidMinVersionKey = 'android_min_version';
  static const _iosMinVersionKey = 'ios_min_version';

  /// The App Store link needs the numeric app id, which only exists once the
  /// app is published, so it comes from Remote Config.
  static const _iosStoreUrlKey = 'ios_store_url';

  static const _defaultMinVersion = '1.0.0';

  bool get _isIos =>
      (_platformOverride ?? defaultTargetPlatform) == TargetPlatform.iOS;

  String get _minVersionKey =>
      _isIos ? _iosMinVersionKey : _androidMinVersionKey;

  @override
  String get storeName => _isIos ? 'App Store' : 'Play Store';

  @override
  String get updateMessage =>
      'A new version of Greener is available. Please update to keep using the app.';

  @override
  Future<bool> isUpdateRequired() async {
    try {
      await _fetchConfig();
      if (!_remoteConfig.getBool(_enabledKey)) return false;
      final info = await getVersionInfo();
      return compareVersions(info.current, info.minimum) < 0;
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Force update check failed, letting the user in');
      return false;
    }
  }

  @override
  Future<({String current, String minimum})> getVersionInfo() async {
    final current = (await _packageInfo()).version;
    final configured = _remoteConfig.getString(_minVersionKey).trim();
    // A typo in the console must not block anyone.
    final minimum =
        _isValidVersion(configured) ? configured : _defaultMinVersion;
    return (current: current, minimum: minimum);
  }

  @override
  Future<bool> openStore() async {
    try {
      final url = await _storeUrl();
      if (url == null) return false;
      return await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not open the $storeName');
      return false;
    }
  }

  Future<void> _fetchConfig() async {
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 5),
      // Release builds are throttled by Firebase if they fetch too often.
      minimumFetchInterval:
          kDebugMode ? Duration.zero : const Duration(hours: 1),
    ));
    await _remoteConfig.setDefaults(const {
      _enabledKey: false,
      _androidMinVersionKey: _defaultMinVersion,
      _iosMinVersionKey: _defaultMinVersion,
      _iosStoreUrlKey: '',
    });
    await _remoteConfig.fetchAndActivate();
  }

  Future<String?> _storeUrl() async {
    if (_isIos) {
      final url = _remoteConfig.getString(_iosStoreUrlKey).trim();
      return url.isEmpty ? null : url;
    }
    // The Play Store link only needs the package name.
    final packageName = (await _packageInfo()).packageName;
    return 'https://play.google.com/store/apps/details?id=$packageName';
  }

  static final _versionPattern = RegExp(r'^\d+\.\d+\.\d+$');

  static bool _isValidVersion(String version) =>
      _versionPattern.hasMatch(version.split('+').first);

  /// Compares `MAJOR.MINOR.PATCH` versions, ignoring any `+build` suffix.
  /// Returns a negative number if [a] is older than [b], 0 if equal,
  /// positive if newer. Missing or non-numeric parts count as 0.
  @visibleForTesting
  static int compareVersions(String a, String b) {
    List<int> parts(String v) {
      final numbers = v.split('+').first.split('.');
      return List.generate(3,
          (i) => i < numbers.length ? int.tryParse(numbers[i].trim()) ?? 0 : 0);
    }

    final pa = parts(a), pb = parts(b);
    for (var i = 0; i < 3; i++) {
      if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
    }
    return 0;
  }
}
