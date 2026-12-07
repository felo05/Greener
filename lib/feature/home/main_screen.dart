import 'package:material_ui/material_ui.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/feature/favorite/repository/i_favorite_repository.dart';
import 'package:greener/feature/my_garden/repository/i_my_garden_repository.dart';
import 'package:sliding_clipped_nav_bar/sliding_clipped_nav_bar.dart';
import '../../core/di/service_locator.dart';
import '../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../core/services/notification_service/i_notification_service.dart';
import '../favorite/view/screen/favorite_screen.dart';
import '../my_garden/view/screen/my_garden_screen.dart';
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
      final notificationService = sl<INotificationService>();
      await notificationService.initialize();
      await notificationService.requestPermissions();

      if (notificationService.hasReminders) {
        await notificationService.startDailyNotifications();
      }
    } catch (e, stack) {
      await sl<ICrashlyticsService>()
          .recordNonFatal(e, stack, reason: 'Main screen initialization failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    // FavoriteCubit / MyGardenCubit are provided app-wide in main.dart.
    return Scaffold(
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
        activeColor: Constants.brand600,
        backgroundColor: Constants.whiteBackground,
      ),
    );
  }
}
