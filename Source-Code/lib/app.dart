import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'providers/contacts_controller.dart';
import 'providers/preparedness_controller.dart';
import 'providers/storm_controller.dart';
import 'providers/storm_scope.dart';
import 'providers/theme_controller.dart';
import 'screens/checklist_screen.dart';
import 'screens/emergency_screen.dart';
import 'screens/guides_screen.dart';
import 'screens/home_screen.dart';
import 'screens/tracker_screen.dart';
import 'services/local_storage_service.dart';
import 'theme/app_theme.dart';

class StormSafeApp extends StatefulWidget {
  const StormSafeApp({super.key, this.storage});

  final LocalStorageService? storage;

  @override
  State<StormSafeApp> createState() => _StormSafeAppState();
}

class _StormSafeAppState extends State<StormSafeApp> {
  late final StormController _stormController;
  late final PreparednessController _preparednessController;
  late final ContactsController _contactsController;
  late final ThemeController _themeController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _stormController = StormController(storage: widget.storage);
    _preparednessController = PreparednessController(storage: widget.storage);
    _contactsController = ContactsController(storage: widget.storage);
    _themeController = ThemeController(storage: widget.storage);
  }

  @override
  void dispose() {
    _stormController.dispose();
    _preparednessController.dispose();
    _contactsController.dispose();
    _themeController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return StormScope(
      storm: _stormController,
      preparedness: _preparednessController,
      contacts: _contactsController,
      theme: _themeController,
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _themeController.themeMode,
            home: Scaffold(
              body: IndexedStack(
                index: _selectedIndex,
                children: [
                  HomeScreen(onNavigateToTab: _selectTab),
                  const TrackerScreen(),
                  const GuidesScreen(),
                  const ChecklistScreen(),
                  const EmergencyScreen(),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _selectTab,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.shield_outlined),
                    selectedIcon: Icon(Icons.shield),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bolt_outlined),
                    selectedIcon: Icon(Icons.bolt),
                    label: 'Tracker',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book),
                    label: 'Guides',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.checklist_outlined),
                    selectedIcon: Icon(Icons.checklist),
                    label: 'Kit',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.sos_outlined),
                    selectedIcon: Icon(Icons.sos),
                    label: 'SOS',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
