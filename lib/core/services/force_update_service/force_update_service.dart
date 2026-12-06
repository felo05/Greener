import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'i_force_update_service.dart';

class ForceUpdateService extends IForceUpdateService {
  static FirebaseRemoteConfig? _remoteConfig;

  // Hardcoded app constants
  final String _androidStoreUrl =
      'https://play.google.com/store/apps/details?id=com.example.flexana';
  final String _iosStoreUrl =
      'https://apps.apple.com/us/app/flexana/id6753220223';
  final String _updateMessageAndroid =
      'A new version of Flexana is available. Please update to continue using the app.';
  final String _updateMessageIos =
      'A new version of Flexana is available. Please update to continue using the app.';

  // Default values for Remote Config parameters (only version control)
  final Map<String, dynamic> _defaults = {
    'android_min_version': '1.0.0',
    'ios_min_version': '1.0.0',
    'force_update_enabled': false,
  };

  // ========== VERSION CHECKER METHODS ==========

  /// Get the current app version from package info
  Future<String> _getCurrentVersion() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e) {
      return '0.0.0'; // Fallback version
    }
  }

  /// Parse version string into list of integers
  /// Example: "1.1.4" -> [1, 1, 4]
  List<int> _parseVersion(String version) {
    try {
      // Remove any build number suffix (e.g., "1.1.4+1" -> "1.1.4")
      final cleanVersion = version.split('+').first;

      return cleanVersion
          .split('.')
          .map((part) => int.tryParse(part.trim()) ?? 0)
          .toList();
    } catch (e) {
      return [0, 0, 0];
    }
  }

  /// Compare two version strings
  /// Returns:
  /// -1 if v1 < v2 (v1 is older)
  ///  0 if v1 == v2 (same version)
  ///  1 if v1 > v2 (v1 is newer)
  int _compareVersions(String v1, String v2) {
    final version1Parts = _parseVersion(v1);
    final version2Parts = _parseVersion(v2);

    // Ensure both have 3 parts (MAJOR.MINOR.PATCH)
    while (version1Parts.length < 3) {
      version1Parts.add(0);
    }
    while (version2Parts.length < 3) {
      version2Parts.add(0);
    }

    // Compare each part (MAJOR, MINOR, PATCH)
    for (int i = 0; i < 3; i++) {
      if (version1Parts[i] < version2Parts[i]) {
        return -1; // v1 is older
      } else if (version1Parts[i] > version2Parts[i]) {
        return 1; // v1 is newer
      }
    }

    return 0; // Same version
  }

  /// Check if current version is lower than minimum required version
  /// Returns true if update is required
  bool _isUpdateRequired(String currentVersion, String minimumVersion) {
    try {
      final comparison = _compareVersions(currentVersion, minimumVersion);
      return comparison < 0; // Current is older than minimum
    } catch (e) {
      return false; // If comparison fails, don't force update
    }
  }

  /// Check if version string is valid
  bool _isValidVersion(String version) {
    final versionRegex = RegExp(r'^\d+\.\d+\.\d+$');
    final cleanVersion = version.split('+').first;
    return versionRegex.hasMatch(cleanVersion);
  }

  // ========== FORCE UPDATE SERVICE METHODS ==========

  /// Initialize Firebase Remote Config
  Future<void> _initialize() async {
    try {
      _remoteConfig = FirebaseRemoteConfig.instance;

      // Set config settings
      await _remoteConfig!.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(seconds: 10),
        ),
      );

      // Set default values
      await _remoteConfig!.setDefaults(_defaults);

      // Fetch and activate
      await _remoteConfig!.fetchAndActivate();
    } catch (e) {
      // If initialization fails, use defaults
      // Don't block app startup
    }
  }

  /// Check if force update is required
  @override
  Future<bool> checkForceUpdate() async {
    try {
      await _initialize();
      // Check if force update is enabled
      final isEnabled = _getForceUpdateEnabled();
      if (!isEnabled) return false;

      // Get current version
      final currentVersion = await _getCurrentVersion();

      // Get minimum required version for current platform
      final minimumVersion = _getMinimumVersion();

      // Compare versions
      final updateRequired = _isUpdateRequired(currentVersion, minimumVersion);

      return updateRequired;
    } catch (e) {
      // If check fails, don't force update
      return false;
    }
  }

  /// Get minimum version for current platform
  String _getMinimumVersion() {
    try {
      if (_remoteConfig == null) {
        return _defaults[_getMinVersionKey()] as String;
      }

      final minVersion = _remoteConfig!.getString(_getMinVersionKey());

      // Validate version format
      if (_isValidVersion(minVersion)) {
        return minVersion;
      }

      return _defaults[_getMinVersionKey()] as String;
    } catch (e) {
      return _defaults[_getMinVersionKey()] as String;
    }
  }

  /// Get force update enabled status
  bool _getForceUpdateEnabled() {
    try {
      if (_remoteConfig == null) {
        return _defaults['force_update_enabled'] as bool;
      }
      return _remoteConfig!.getBool('force_update_enabled');
    } catch (e) {
      return _defaults['force_update_enabled'] as bool;
    }
  }

  /// Get update message for current platform (hardcoded)
  @override
  String getUpdateMessage() {
    return defaultTargetPlatform == TargetPlatform.iOS
        ? _updateMessageIos
        : _updateMessageAndroid;
  }

  /// Get store URL for current platform (hardcoded)
  String _getStoreUrl() {
    return defaultTargetPlatform == TargetPlatform.iOS
        ? _iosStoreUrl
        : _androidStoreUrl;
  }

  /// Get minimum version key for current platform
  String _getMinVersionKey() {
    return defaultTargetPlatform == TargetPlatform.iOS
        ? 'ios_min_version'
        : 'android_min_version';
  }

  /// Get version info for display - returns the minimum required version
  @override
  Future<Map<String, String>> getVersionInfo() async {
    final minimumVersion = _getMinimumVersion();
    final currentVersion = await _getCurrentVersion();

    return {'current': currentVersion, 'minimum': minimumVersion};
  }

  // ========== STORE REDIRECT SERVICE METHODS ==========

  /// Open the app store for the current platform
  @override
  Future<bool> openStore() async {
    try {
      final storeUrl = _getStoreUrl();
      return await _openUrl(storeUrl);
    } catch (e) {
      return false;
    }
  }

  /// Open a specific URL
  Future<bool> _openUrl(String url) async {
    try {
      final uri = Uri.parse(url);

      // Try to launch the URL
      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get platform-specific store name
  @override
  String getStoreName() {
    return defaultTargetPlatform == TargetPlatform.iOS
        ? 'App Store'
        : 'Play Store';
  }

  /// Try to open market:// URL first (for Android), then fallback to web URL
  @override
  Future<bool> openAndroidStore() async {
    try {
      // Try market:// URL first (opens Play Store app directly)
      final marketUri = Uri.parse(_androidStoreUrl);
      final canLaunchMarket = await canLaunchUrl(marketUri);

      if (canLaunchMarket) {
        return await launchUrl(marketUri, mode: LaunchMode.externalApplication);
      }

      // Fallback to web URL
      final webUri = Uri.parse(_androidStoreUrl);
      return await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      return false;
    }
  }

  /// Open iOS App Store
  @override
  Future<bool> openIosStore() async {
    try {
      final uri = Uri.parse(_iosStoreUrl);
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      return false;
    }
  }
}
