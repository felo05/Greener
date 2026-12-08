import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/notification_service/i_notification_service.dart';

/// The two daily watering-reminder times, as picked in Settings.
class ReminderTimesCubit extends Cubit<ReminderTimes> {
  ReminderTimesCubit(this._notifications) : super(_notifications.reminderTimes);

  final INotificationService _notifications;

  /// [minutes] after midnight.
  Future<void> setMorning(int minutes) =>
      _save(state.copyWith(morning: minutes));

  /// [minutes] after midnight.
  Future<void> setEvening(int minutes) =>
      _save(state.copyWith(evening: minutes));

  Future<void> _save(ReminderTimes times) async {
    if (times == state) return;
    emit(times);
    await _notifications.setReminderTimes(times);
  }
}
