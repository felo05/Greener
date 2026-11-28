import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/core/interface/i_api_service.dart';
import 'package:greener/feature/favorite/repository/i_favorite_repository.dart';
import 'package:greener/feature/my_garden/repository/i_my_garden_repository.dart';
import 'package:sliding_clipped_nav_bar/sliding_clipped_nav_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/kapi.dart';
import '../../core/di/service_locator.dart';
import '../../core/services/notification_helper.dart';
import '../favorite/view/screen/favorite_screen.dart';
import '../favorite/viewmodel/favorite_cubit.dart';
import '../my_garden/view/screen/my_garden_screen.dart';
import '../my_garden/viewmodel/my_garden_cubit.dart';
import '../profile/view/screen/profile_screen.dart';
import 'home_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize repositories with pre-loading
      await Future.wait([
        sl<IFavoriteRepository>().getFavoriteIds(),
        sl<IMyGardenRepository>().getMyGardenIds(),
      ]);

      // Initialize notifications
      await NotificationHelper.initialize();
      await NotificationHelper.requestPermissions();

      if (NotificationHelper.notificationData.isNotEmpty) {
        NotificationHelper.startDailyNotifications();
      }

      // Initialize Gemini with proper error handling
        Gemini.init(apiKey: KApi.geminiKey);

      // Initialize API service
      sl<IApiService>().initialize();
    } catch (e) {
      debugPrint('Error during app initialization: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<FavoriteCubit>(
          create: (context) => FavoriteCubit(sl<IFavoriteRepository>()),
        ),
        BlocProvider<MyGardenCubit>(
          create: (context) => MyGardenCubit(sl<IMyGardenRepository>()),
        ),
      ],
      child: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: const [
            HomeScreen(),
            FavoriteScreen(),
            MyGardenScreen(),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: SlidingClippedNavBar(
          barItems: [
            BarItem(
              icon: Icons.home,
              title: 'Home',
            ),
            BarItem(
              icon: Icons.favorite,
              title: 'Favorite',
            ),
            BarItem(
              icon: Icons.grass,
              title: 'My Garden',
            ),
            BarItem(
              icon: Icons.person,
              title: 'Profile',
            ),
          ],
          selectedIndex: selectedIndex,
          onButtonPressed: (int index) {
            setState(() {
              selectedIndex = index;
            });
          },
          activeColor: baseColor,
          backgroundColor: whitenColor,
        ),
      ),
    );
  }
}
