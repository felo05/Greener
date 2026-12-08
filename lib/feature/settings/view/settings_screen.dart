import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/constants.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/localization/app_locales.dart';
import '../../../core/services/app_shortcuts_service/app_shortcuts_service.dart';
import '../../../core/services/notification_service/i_notification_service.dart';
import '../../../core/utils/failure.dart';
import '../../../core/utils/p_device_type.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/p_max_width.dart';
import '../../../core/widgets/p_text.dart';
import '../../../core/widgets/p_textfield.dart';
import '../../../core/widgets/toasters_util.dart';
import '../../authentication/session/session_cubit.dart';
import '../viewmodel/reminder_times_cubit.dart';

/// Language, watering-reminder times and account deletion.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReminderTimesCubit(sl<INotificationService>()),
      child: Scaffold(
        backgroundColor: Constants.whiteBackground,
        appBar: CustomAppBar(isBackButton: true, title: 'settings.title'.tr()),
        body: PMaxWidthBox(
          maxWidth: PMaxWidth.form,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: const [
              _LanguageSection(),
              _ReminderSection(),
              _AccountSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageSection extends StatelessWidget {
  const _LanguageSection();

  Future<void> _select(BuildContext context, Locale locale) async {
    if (context.locale == locale) return;
    await context.setLocale(locale);
    // Screens already open switch too, keeping their state.
    rebuildAllWidgets();
    // The reminders' and shortcuts' text is in the app's language.
    await sl<INotificationService>().startDailyNotifications();
    await sl<AppShortcutsService>().updateShortcuts();
  }

  @override
  Widget build(BuildContext context) {
    final current = context.locale;
    return _Section(
      title: 'settings.language'.tr(),
      children: [
        for (final locale in AppLocales.supported)
          ListTile(
            leading: const Icon(Icons.language, color: Constants.gray600),
            title: _tileText(AppLocales.nativeName(locale)),
            trailing: locale == current
                ? const Icon(Icons.check_circle, color: Constants.brand600)
                : null,
            selected: locale == current,
            onTap: () => _select(context, locale),
          ),
      ],
    );
  }
}

class _ReminderSection extends StatelessWidget {
  const _ReminderSection();

  static TimeOfDay _time(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

  Future<void> _pick(BuildContext context, int current,
      Future<void> Function(int minutes) save) async {
    final picked =
        await showTimePicker(context: context, initialTime: _time(current));
    if (picked == null) return;
    await save(picked.hour * 60 + picked.minute);
    await ToastersUtil.showSuccess(msg: 'settings.reminder_saved'.tr());
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReminderTimesCubit>();
    final times = context.watch<ReminderTimesCubit>().state;
    final localizations = MaterialLocalizations.of(context);
    Widget tile(String label, IconData icon, int minutes,
            Future<void> Function(int) save) =>
        ListTile(
          leading: Icon(icon, color: Constants.gray600),
          title: _tileText(label),
          trailing: PText(
            title: localizations.formatTimeOfDay(_time(minutes)),
            size: PSize.textMD,
            fontWeight: FontWeight.w600,
            fontColor: Constants.brand600,
          ),
          onTap: () => _pick(context, minutes, save),
        );

    return _Section(
      title: 'settings.reminders'.tr(),
      subtitle: 'settings.reminders_hint'.tr(),
      children: [
        tile('settings.morning'.tr(), Icons.wb_sunny_outlined, times.morning,
            cubit.setMorning),
        tile('settings.evening'.tr(), Icons.nightlight_outlined, times.evening,
            cubit.setEvening),
      ],
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection();

  Future<void> _deleteAccount(BuildContext context) async {
    final session = context.read<SessionCubit>();
    final needsPassword = session.deleteNeedsPassword;
    final confirmed = await showDialog<_DeleteConfirmation>(
      context: context,
      builder: (_) => _DeleteAccountDialog(needsPassword: needsPassword),
    );
    if (confirmed == null || !context.mounted) return;

    // Removed through the route, not Navigator.pop: on success the app
    // replaces the whole stack with the login screen.
    final navigator = Navigator.of(context);
    final progress = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(canPop: false, child: LoadingIndicator()),
    );
    navigator.push(progress);
    final failure = await session.deleteAccount(password: confirmed.password);
    if (progress.isActive) navigator.removeRoute(progress);

    if (failure == null) {
      await ToastersUtil.showSuccess(msg: 'settings.account_deleted'.tr());
    } else if (failure is! CancelledFailure) {
      await ToastersUtil.showFailed(msg: failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'settings.account'.tr(),
      children: [
        ListTile(
          leading: const Icon(Icons.delete_forever, color: Constants.error600),
          title: PText(
            title: 'settings.delete_account'.tr(),
            size: PSize.textMD,
            fontWeight: FontWeight.w600,
            fontColor: Constants.error600,
          ),
          subtitle: PText(
            title: 'settings.delete_account_hint'.tr(),
            size: PSize.textSM,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray500,
          ),
          onTap: () => _deleteAccount(context),
        ),
      ],
    );
  }
}

/// What the delete dialog returns when the user confirms.
class _DeleteConfirmation {
  const _DeleteConfirmation(this.password);

  /// Null for Google accounts, which confirm by signing in again.
  final String? password;
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.needsPassword});

  final bool needsPassword;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  bool get _canConfirm => !widget.needsPassword || _password.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: PText(
        title: 'settings.delete_title'.tr(),
        size: PSize.textXL,
        fontWeight: FontWeight.w700,
        fontColor: Constants.gray900,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PText(
              title: 'settings.delete_body'.tr(),
              size: PSize.textMD,
              fontWeight: FontWeight.w400,
              fontColor: Constants.gray700,
            ),
            const SizedBox(height: 12),
            PText(
              title: widget.needsPassword
                  ? 'settings.enter_password'.tr()
                  : 'settings.google_reauth'.tr(),
              size: PSize.textSM,
              fontWeight: FontWeight.w500,
              fontColor: Constants.gray600,
            ),
            if (widget.needsPassword) ...[
              const SizedBox(height: 12),
              PTextField(
                controller: _password,
                hintText: 'auth.password'.tr(),
                isObscured: true,
                textInputAction: TextInputAction.done,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('common.cancel'.tr()),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Constants.error600),
          onPressed: _canConfirm
              ? () => Navigator.pop(
                  context,
                  _DeleteConfirmation(
                      widget.needsPassword ? _password.text : null))
              : null,
          child: Text('settings.delete'.tr()),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, this.subtitle, required this.children});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
            child: Semantics(
              header: true,
              child: PText(
                title: title,
                size: PSize.textSM,
                fontWeight: FontWeight.w600,
                fontColor: Constants.brand600,
              ),
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
              child: PText(
                title: subtitle!,
                size: PSize.textXS,
                fontWeight: FontWeight.w400,
                fontColor: Constants.gray500,
              ),
            ),
          Card(
            color: Constants.white,
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Constants.gray200),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

Widget _tileText(String text) => PText(
      title: text,
      size: PSize.textMD,
      fontWeight: FontWeight.w500,
      fontColor: Constants.gray800,
    );
