import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'providers/contacts_controller.dart';
import 'providers/notification_controller.dart';
import 'providers/preferences_controller.dart';
import 'providers/preparedness_controller.dart';
import 'providers/storm_controller.dart';
import 'providers/storm_scope.dart';
import 'providers/theme_controller.dart';
import 'providers/weather_controller.dart';
import 'screens/emergency_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/safety_hub_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/tracker_screen.dart';
import 'services/local_storage_service.dart';
import 'theme/app_theme.dart';

class StormSafeApp extends StatefulWidget {
  const StormSafeApp({
    super.key,
    this.storage,
    this.showSplash = true,
    this.showOnboarding,
  });

  final LocalStorageService? storage;
  final bool showSplash;
  final bool? showOnboarding;

  @override
  State<StormSafeApp> createState() => _StormSafeAppState();
}

class _StormSafeAppState extends State<StormSafeApp> {
  late final StormController _stormController;
  late final PreparednessController _preparednessController;
  late final ContactsController _contactsController;
  late final ThemeController _themeController;
  late final WeatherController _weatherController;
  late final NotificationController _notificationController;
  late final PreferencesController _preferencesController;

  @override
  void initState() {
    super.initState();
    _notificationController = NotificationController(storage: widget.storage);
    _preferencesController = PreferencesController(storage: widget.storage);
    _stormController = StormController(
      storage: widget.storage,
      onAllClearFinished: () {
        _notificationController.sendSafetyReminder(
          id: 2010,
          title: '30-30 All-Clear Complete',
          body: '30 minutes have passed since the last thunder. Check for fallen lines or floods before stepping out.',
        );
      },
    );
    _preparednessController = PreparednessController(storage: widget.storage);
    _contactsController = ContactsController(storage: widget.storage);
    _themeController = ThemeController(storage: widget.storage);
    _weatherController = WeatherController(storage: widget.storage);
    if (widget.storage != null && _weatherController.hasLocation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _weatherController.refreshWeatherAndAlerts();
        }
      });
    }
  }

  @override
  void dispose() {
    _stormController.dispose();
    _preparednessController.dispose();
    _contactsController.dispose();
    _themeController.dispose();
    _weatherController.dispose();
    _notificationController.dispose();
    _preferencesController.dispose();
    super.dispose();
  }

  bool get _shouldShowOnboarding {
    if (widget.showOnboarding != null) return widget.showOnboarding!;
    final completed = widget.storage?.readBool(AppConstants.keyOnboardingCompleted) ?? false;
    return !completed;
  }

  ThemeData _applyHighContrast(ThemeData base, bool enabled) {
    if (!enabled) return base;
    final highContrastBorder = base.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.72)
        : const Color(0xFF07162B);
    return base.copyWith(
      cardTheme: base.cardTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: highContrastBorder, width: 1.8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StormScope(
      storm: _stormController,
      preparedness: _preparednessController,
      contacts: _contactsController,
      theme: _themeController,
      weather: _weatherController,
      notifications: _notificationController,
      preferences: _preferencesController,
      storage: widget.storage,
      child: ListenableBuilder(
        listenable: Listenable.merge([_themeController, _preferencesController]),
        builder: (context, _) {
          const mainShell = _MainShell();
          final postSplashScreen = _shouldShowOnboarding
              ? OnboardingScreen(
                  nextScreen: mainShell,
                  storage: widget.storage,
                )
              : mainShell;

          final lightTheme = _applyHighContrast(
            AppTheme.light,
            _preferencesController.highContrast,
          );
          final darkTheme = _applyHighContrast(
            AppTheme.dark,
            _preferencesController.highContrast,
          );

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: _themeController.themeMode,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(_preferencesController.textScaleFactor),
                  disableAnimations: _preferencesController.reduceMotion || media.disableAnimations,
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: widget.showSplash
                ? SplashScreen(nextScreen: postSplashScreen)
                : postSplashScreen,
          );
        },
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _selectedIndex = 0;
  int _safetyInitialSection = 0;

  void _selectTab(int index, {int safetySection = 0}) {
    setState(() {
      _selectedIndex = index;
      if (index == 2) {
        _safetyInitialSection = safetySection;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            onNavigateToTab: _selectTab,
            onOpenKit: () => _selectTab(2, safetySection: 1),
          ),
          const TrackerScreen(),
          SafetyHubScreen(initialSection: _safetyInitialSection),
          const EmergencyScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.thunderstorm_outlined),
              selectedIcon: Icon(Icons.thunderstorm_rounded),
              label: 'Tracker',
            ),
            NavigationDestination(
              icon: Icon(Icons.umbrella_outlined),
              selectedIcon: Icon(Icons.umbrella_rounded),
              label: 'Safety',
            ),
            NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              selectedIcon: Icon(Icons.shield_rounded),
              label: 'SOS',
            ),
          ],
        ),
      ),
    );
  }
}
