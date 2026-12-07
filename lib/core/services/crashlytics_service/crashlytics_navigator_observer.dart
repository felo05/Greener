import 'package:flutter/widgets.dart';

import 'i_crashlytics_service.dart';

/// Leaves a breadcrumb for every screen and dialog change, and keeps the
/// `screen` custom key on the route the user is looking at, so a report says
/// where it happened and how the user got there.
///
/// Name page routes with `RouteSettings(name: ...)`; unnamed routes show up
/// by their route type.
class CrashlyticsNavigatorObserver extends NavigatorObserver {
  CrashlyticsNavigatorObserver(this._crashlytics);

  final ICrashlyticsService _crashlytics;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _moved('push', to: route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _moved('pop ${nameOf(route)}', to: previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _moved('replace ${oldRoute == null ? '' : nameOf(oldRoute)}',
          to: newRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _crashlytics.log('Navigation: remove ${nameOf(route)}');

  void _moved(String action, {required Route<dynamic>? to}) {
    final name = to == null ? null : nameOf(to);
    _crashlytics.log('Navigation: $action -> ${name ?? 'none'}');
    if (name != null) _crashlytics.setCustomKey('screen', name);
  }

  @visibleForTesting
  static String nameOf(Route<dynamic> route) =>
      route.settings.name ?? route.runtimeType.toString();
}
