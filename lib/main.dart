import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/feature/authentication/login/login_screen.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:greener/feature/home/main_screen.dart';
import 'package:greener/core/di/service_locator.dart';
import 'package:greener/core/firebase_options.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/services/api_service/i_api_service.dart';
import 'package:greener/core/services/crashlytics_service/i_crashlytics_service.dart';
import 'package:greener/core/services/force_update_service/force_update_screen.dart';
import 'package:greener/core/services/force_update_service/i_force_update_service.dart';
import 'package:greener/core/services/storage_service/i_storage_service.dart';
import 'package:greener/core/widgets/toasters_util.dart';
import 'package:greener/feature/authentication/session/session_cubit.dart';
import 'package:greener/feature/favorite/viewmodel/favorite_cubit.dart';
import 'package:greener/feature/my_garden/viewmodel/my_garden_cubit.dart';
import 'package:greener/feature/plant_collection/model/plant_collection.dart';
import 'package:greener/feature/plant_collection/repository/i_plant_collection_repository.dart';
import 'package:greener/feature/plant_collection/viewmodel/plant_collection_cubit.dart';
import 'package:greener/feature/onboarding/view/screen/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  await sl<IStorageService>().initialize();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await _setUpCrashReporting();
  await _activateAppCheck();
  // Needs Firebase: the Perenual key is read from Firestore.
  sl<IApiService>().initialize();
  // Checked first: an outdated build shouldn't reach login or the main screen.
  final updateRequired = await sl<IForceUpdateService>().isUpdateRequired();
  // Firebase Auth's persisted session decides whether the user is logged in.
  final isLoggedIn = await sl<IAuthenticationRepository>().restoreSession();
  runApp(MyApp(isLoggedIn: isLoggedIn, updateRequired: updateRequired));
}

/// Sends uncaught errors to Crashlytics and tags reports with the signed-in
/// user. Reports are only sent from release/profile builds, so debugging
/// doesn't fill the console.
Future<void> _setUpCrashReporting() async {
  final crashlytics = sl<ICrashlyticsService>();
  await crashlytics.setCollectionEnabled(!kDebugMode);

  // Errors inside the Flutter framework (build, layout, paint).
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    crashlytics.recordFlutterError(details);
  };
  // Uncaught async errors outside the framework.
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };

  // Covers login, logout and the restored session in one place.
  sl<FirebaseAuth>()
      .authStateChanges()
      .listen((user) => crashlytics.setUserId(user?.uid ?? ''));
}

/// App Check proves requests come from this genuine app, so a copied Firebase
/// config can't be used to spend the Gemini quota (Firebase AI Logic) or hit
/// Firestore/Auth from elsewhere.
///
/// Release builds use Play Integrity / App Attest. Debug builds use the debug
/// provider: on first run it logs a debug token (logcat: "DebugAppCheckProvider",
/// Xcode console: "Firebase App Check debug token") that must be added in
/// Firebase console > App Check > Apps > Manage debug tokens.
Future<void> _activateAppCheck() async {
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
  } catch (e) {
    // Don't block startup; protected calls will fail until App Check works.
    debugPrint('App Check activation failed: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.isLoggedIn,
    this.updateRequired = false,
  });

  final bool isLoggedIn;
  final bool updateRequired;
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final IStorageService storageService = sl<IStorageService>();
    // Provided above MaterialApp so every pushed route (plant details, plant
    // lists, search) shares the same favorite/garden state as the tabs.
    return MultiBlocProvider(
      providers: [
        BlocProvider<FavoriteCubit>(
          create: (_) => FavoriteCubit(
            sl<IPlantCollectionRepository>(
                instanceName: PlantCollection.favorites.name),
            signedOut: sl<IAuthenticationRepository>().signedOut,
          ),
        ),
        BlocProvider<MyGardenCubit>(
          create: (_) => MyGardenCubit(
            sl<IPlantCollectionRepository>(
                instanceName: PlantCollection.garden.name),
            signedOut: sl<IAuthenticationRepository>().signedOut,
          ),
        ),
        BlocProvider<SessionCubit>(
          create: (_) => SessionCubit(
            authRepository: sl(),
            notificationService: sl(),
            crashlytics: sl(),
          ),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          // One place for these, not one per heart / leaf icon on screen.
          _plantCollectionErrors<FavoriteCubit>(),
          _plantCollectionErrors<MyGardenCubit>(),
          BlocListener<SessionCubit, SessionState>(
            listenWhen: (_, state) => state is SessionSignedOut,
            // The plant lists clear themselves: they observe the sign-out.
            listener: (context, _) {
              navigatorKey.currentState?.pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ],
        child: ScreenUtilInit(
          designSize: PDeviceType.designSizeFor(MediaQuery.sizeOf(context)),
          child: MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            home: updateRequired
                ? ForceUpdateScreen(sl<IForceUpdateService>())
                : storageService.isFirstTime()
                    ? const OnboardingScreen()
                    : isLoggedIn
                        ? const MainScreen()
                        : const LoginScreen(),
          ),
        ),
      ),
    );
  }

  static BlocListener<C, PlantCollectionState>
      _plantCollectionErrors<C extends PlantCollectionCubit>() =>
          BlocListener<C, PlantCollectionState>(
            listenWhen: (_, state) => state is PlantCollectionActionFailed,
            listener: (_, state) => ToastersUtil.showFailed(
                msg: (state as PlantCollectionActionFailed).message),
          );
}
