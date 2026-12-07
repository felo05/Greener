part of 'splash_cubit.dart';

/// Where the app goes once the startup checks are done.
enum SplashDestination { forceUpdate, onboarding, main, login }

@immutable
sealed class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object?> get props => const [];
}

/// The startup checks are running.
final class SplashLoading extends SplashState {
  const SplashLoading();
}

final class SplashDone extends SplashState {
  const SplashDone(this.destination);

  final SplashDestination destination;

  @override
  List<Object?> get props => [destination];
}
