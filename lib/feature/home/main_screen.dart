import 'package:material_ui/material_ui.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/di/service_locator.dart';
import 'package:greener/core/services/crashlytics_service/i_crashlytics_service.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sliding_clipped_nav_bar/sliding_clipped_nav_bar.dart';
import '../authentication/session/session_cubit.dart';
import '../favorite/viewmodel/favorite_cubit.dart';
import '../my_garden/viewmodel/my_garden_cubit.dart';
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

  /// Keeps the tabs' state (scroll, loaded data) when a rotation or resize
  /// swaps the bottom bar for the rail and moves the pages in the tree.
  final _pagesKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // The lists back the heart / leaf icons on every screen, so load them
    // now rather than when their tab is first opened.
    context.read<FavoriteCubit>().load();
    context.read<MyGardenCubit>().load();
    context.read<SessionCubit>().start();
    _reportTab();
  }

  static const _destinations = [
    (icon: Icons.home, label: 'Home'),
    (icon: Icons.favorite, label: 'Favorite'),
    (icon: Icons.grass, label: 'My Garden'),
    (icon: Icons.person, label: 'Profile'),
  ];

  void _select(int index) {
    if (index == selectedIndex) return;
    setState(() => selectedIndex = index);
    _reportTab();
  }

  /// Tabs aren't routes, so the navigator observer doesn't see them.
  void _reportTab() {
    final tab = _destinations[selectedIndex].label;
    sl<ICrashlyticsService>()
      ..log('Tab: $tab')
      ..setCustomKey('tab', tab);
  }

  @override
  Widget build(BuildContext context) {
    // FavoriteCubit / MyGardenCubit are provided app-wide in main.dart.
    final pages = IndexedStack(
      key: _pagesKey,
      index: selectedIndex,
      children: const [
        HomeScreen(),
        FavoriteScreen(),
        MyGardenScreen(),
        ProfileScreen(),
      ],
    );

    // Phones keep the bottom bar; wider windows (tablets, landscape) get a
    // side rail so the content keeps its height and the targets stay in reach.
    final windowSize = PWindowSize.of(context);
    if (windowSize.isCompact) {
      return Scaffold(
        body: pages,
        bottomNavigationBar: SlidingClippedNavBar(
          barItems: [
            for (final d in _destinations)
              BarItem(icon: d.icon, title: d.label),
          ],
          selectedIndex: selectedIndex,
          onButtonPressed: _select,
          activeColor: Constants.brand600,
          backgroundColor: Constants.whiteBackground,
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            right: false,
            child: NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: _select,
              extended: windowSize == PWindowSize.expanded,
              labelType: windowSize == PWindowSize.expanded
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              backgroundColor: Constants.whiteBackground,
              indicatorColor: Constants.brand100,
              selectedIconTheme: const IconThemeData(color: Constants.brand600),
              unselectedIconTheme:
                  const IconThemeData(color: Constants.gray500),
              selectedLabelTextStyle: getPTextStyle(PSize.textSM,
                  color: Constants.brand600, fontWeight: FontWeight.w600),
              unselectedLabelTextStyle: getPTextStyle(PSize.textSM,
                  color: Constants.gray500, fontWeight: FontWeight.w500),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Image.asset('assets/images/Green logo.png', height: 32),
              ),
              destinations: [
                for (final d in _destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    label: Text(d.label),
                  ),
              ],
            ),
          ),
          const VerticalDivider(
              width: 1, thickness: 1, color: Constants.gray200),
          Expanded(child: pages),
        ],
      ),
    );
  }
}
