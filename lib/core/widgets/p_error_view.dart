import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/localization/app_locales.dart';
import 'package:greener/core/services/connectivity_service/connectivity_cubit.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_text.dart';

/// Full-area error with a retry button.
///
/// While the device is offline it says so, instead of the raw error, and
/// retries by itself once the connection returns. Works without a
/// [ConnectivityCubit] above it too (tests, isolated widgets): then it always
/// shows [message].
class PErrorView extends StatelessWidget {
  const PErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final connectivity = context.watch<ConnectivityCubit?>();
    final offline = connectivity != null && !connectivity.isOnline;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Icon(
            offline ? Icons.wifi_off : Icons.error_outline,
            size: 64,
            color: offline ? Constants.gray500 : Constants.error500,
          ),
        ),
        const SizedBox(height: 16),
        if (offline) ...[
          PText(
            title: 'offline.title'.tr(),
            size: PSize.textLG,
            fontWeight: FontWeight.w600,
            fontColor: Constants.gray800,
            alignText: TextAlign.center,
          ),
          const SizedBox(height: 4),
        ],
        PText(
          title:
              offline ? 'offline.retry_when_online'.tr() : trMessage(message),
          size: PSize.textMD,
          fontWeight: FontWeight.w400,
          fontColor: offline ? Constants.gray600 : Constants.error600,
          alignText: TextAlign.center,
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          PButton(
            title: 'common.retry'.tr(),
            leftIcon: Icons.refresh,
            style: PStyle.primary,
            onPressed: onRetry,
          ),
        ],
      ],
    );

    if (connectivity == null || onRetry == null) return content;
    return BlocListener<ConnectivityCubit, bool>(
      bloc: connectivity,
      listenWhen: (wasOnline, online) => !wasOnline && online,
      listener: (_, __) => onRetry!(),
      child: content,
    );
  }
}
