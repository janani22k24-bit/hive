import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/habit_calendar_screen.dart';
import 'screens/history_screen.dart';
import 'screens/hive_groups_screen.dart';
import 'screens/login_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _showSplash = true;
  bool _isAuthenticated = false;
  bool _showLogin = true;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      Builder(
        builder: (navContext) => DashboardScreen(
          onCalculate: () => setState(() => _selectedIndex = 1),
          onOpenSettings: () {
            Navigator.of(navContext).push(
              MaterialPageRoute(
                builder: (_) => SettingsScreen(
                  themeMode: _themeMode,
                  onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
                ),
              ),
            );
          },
        ),
      ),
      const CalculatorScreen(),
      const HabitCalendarScreen(),
      const HiveGroupsScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    final mainShell = Scaffold(
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculate'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Calendar'),
          NavigationDestination(icon: Icon(Icons.hive_outlined), selectedIcon: Icon(Icons.hive), label: 'Hives'),
          NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
        ],
      ),
    );

    return MaterialApp(
      title: 'Hive - RainWater Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: _showSplash
            ? SplashScreen(
                key: const ValueKey('splash'),
                onComplete: () => setState(() => _showSplash = false),
              )
            : !_isAuthenticated
                ? (_showLogin
                    ? LoginScreen(
                        key: const ValueKey('login'),
                        onLoggedIn: () => setState(() => _isAuthenticated = true),
                        onGoToRegister: () => setState(() => _showLogin = false),
                      )
                    : RegistrationScreen(
                        key: const ValueKey('register'),
                        onRegistered: () => setState(() => _isAuthenticated = true),
                      ))
                : KeyedSubtree(
                    key: const ValueKey('main'),
                    child: mainShell,
                  ),
      ),
    );
  }
}
