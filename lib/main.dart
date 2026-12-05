import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/feature/authentication/login/login_screen.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:greener/feature/home/main_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:greener/core/constants/kapi.dart';
import 'package:greener/core/di/service_locator.dart';
import 'package:greener/core/firebase_options.dart';
import 'package:greener/core/interface/i_api_service.dart';
import 'package:greener/core/interface/i_storage_service.dart';
import 'package:greener/feature/favorite/repository/i_favorite_repository.dart';
import 'package:greener/feature/favorite/viewmodel/favorite_cubit.dart';
import 'package:greener/feature/my_garden/repository/i_my_garden_repository.dart';
import 'package:greener/feature/my_garden/viewmodel/my_garden_cubit.dart';
import 'package:greener/feature/onboarding/view/screen/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  await sl<IStorageService>().initialize();
  await Supabase.initialize(
    url: KApi.supabaseUrl,
    publishableKey: KApi.supabaseAnonKey,
  );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await _activateAppCheck();
  // Needs Firebase: the Perenual key is read from Firestore.
  sl<IApiService>().initialize();
  // Firebase Auth's persisted session decides whether the user is logged in.
  final isLoggedIn = await sl<IAuthenticationRepository>().restoreSession();
  runApp(MyApp(isLoggedIn: isLoggedIn));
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
  const MyApp({super.key, required this.isLoggedIn});

  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    final IStorageService storageService = sl<IStorageService>();
    // Provided above MaterialApp so every pushed route (plant details, plant
    // lists, search) shares the same favorite/garden state as the tabs.
    return MultiBlocProvider(
      providers: [
        BlocProvider<FavoriteCubit>(
          create: (_) => FavoriteCubit(sl<IFavoriteRepository>()),
        ),
        BlocProvider<MyGardenCubit>(
          create: (_) => MyGardenCubit(sl<IMyGardenRepository>()),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(360, 640),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: storageService.isFirstTime()
              ? const OnboardingScreen()
              : isLoggedIn
                  ? const MainScreen()
                  : const LoginScreen(),
        ),
      ),
    );
  }
}
