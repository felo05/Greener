import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/feature/authentication/login/login_screen.dart';
import 'package:greener/feature/home/main_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'di/service_locator.dart';
import 'firebase_options.dart';
import 'interface/i_storage_service.dart';
import '../feature/onboarding/view/screen/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await sl<IStorageService>().initialize();
  await dotenv.load();
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey:
        dotenv.env['SUPABASE_ANON_KEY']!,
  );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final IStorageService storageService = sl<IStorageService>();
    return ScreenUtilInit(
      designSize: const Size(360, 640),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: storageService.isFirstTime()
            ? const OnboardingScreen()
            : storageService.isLoggedIn()
                ? const MainScreen()
                : const LoginScreen(),
      ),
    );
  }
}
