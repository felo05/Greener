import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/services/connectivity_service/connectivity_cubit.dart';
import 'package:greener/core/widgets/p_text.dart';

/// Puts a strip under [child] while the device is offline, and briefly says
/// 'offline.back_online'.tr() when the connection returns.
///
/// Wraps the whole app (MaterialApp.builder), so every screen gets it without
/// handling connectivity itself. While the strip shows, it takes the bottom
/// safe-area inset, so the screens above don't pad for it twice.
class ConnectivityBanner extends StatefulWidget {
  const ConnectivityBanner({super.key, required this.child});

  final Widget child;

  /// How long 'offline.back_online'.tr() stays up.
  static const Duration backOnlineDuration = Duration(seconds: 2);

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

enum _Banner { none, offline, backOnline }

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  _Banner _banner = _Banner.none;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    if (!context.read<ConnectivityCubit>().isOnline) _banner = _Banner.offline;
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _onStatus(BuildContext context, bool online) {
    _hideTimer?.cancel();
    if (!online) {
      setState(() => _banner = _Banner.offline);
      return;
    }
    setState(() => _banner = _Banner.backOnline);
    _hideTimer = Timer(ConnectivityBanner.backOnlineDuration, () {
      if (mounted) setState(() => _banner = _Banner.none);
    });
  }

  @override
  Widget build(BuildContext context) {
    final showing = _banner != _Banner.none;
    return BlocListener<ConnectivityCubit, bool>(
      listener: _onStatus,
      child: Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: showing,
              child: widget.child,
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: showing
                ? _strip(_banner)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _strip(_Banner banner) {
    final offline = banner == _Banner.offline;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: offline ? Constants.gray800 : Constants.brand600,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(offline ? Icons.wifi_off : Icons.wifi,
                    size: 18, color: Constants.white),
                const SizedBox(width: 8),
                Flexible(
                  child: PText(
                    title: offline
                        ? 'offline.banner'.tr()
                        : 'offline.back_online'.tr(),
                    size: PSize.textSM,
                    fontWeight: FontWeight.w500,
                    fontColor: Constants.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
