import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/constants.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/services/force_update_service/force_update_screen.dart';
import '../../../core/services/force_update_service/i_force_update_service.dart';
import '../../authentication/login/login_screen.dart';
import '../../home/main_screen.dart';
import '../../onboarding/view/screen/onboarding_screen.dart';
import '../viewmodel/splash_cubit.dart';

/// The first screen: shows the logo while [SplashCubit] runs the startup
/// checks, then replaces itself with the screen they lead to.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashCubit(
        forceUpdateService: sl(),
        authRepository: sl(),
        storageService: sl(),
        crashlytics: sl(),
      )..start(),
      child: BlocListener<SplashCubit, SplashState>(
        listener: (context, state) {
          if (state is! SplashDone) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              settings: RouteSettings(name: state.destination.name),
              builder: (_) => _screenFor(state.destination),
            ),
          );
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          // Light status bar icons on the green.
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: Constants.brand600,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/White logo.png', width: 200.w),
                  SizedBox(height: 48.h),
                  // Not LoadingIndicator: its brand green would vanish here.
                  const CircularProgressIndicator(color: Constants.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _screenFor(SplashDestination destination) =>
      switch (destination) {
        SplashDestination.forceUpdate =>
          ForceUpdateScreen(sl<IForceUpdateService>()),
        SplashDestination.onboarding => const OnboardingScreen(),
        SplashDestination.main => const MainScreen(),
        SplashDestination.login => const LoginScreen(),
      };
}
