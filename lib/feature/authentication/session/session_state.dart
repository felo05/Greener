part of 'session_cubit.dart';

@immutable
sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => const [];
}

final class SessionInitial extends SessionState {
  const SessionInitial();
}

/// The main screen is open for a signed-in user.
final class SessionStarted extends SessionState {
  const SessionStarted();
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}
