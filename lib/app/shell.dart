import 'package:material_ui/material_ui.dart';

import '../features/authors/authors_screen.dart';
import '../features/home/home_screen.dart';
import '../features/modules/modules_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/schedule/schedule_screen.dart';

/// Una pestaña del menú inferior.
class AppTab {
  const AppTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.screen,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
}

const appTabs = <AppTab>[
  AppTab(
    label: 'Inicio',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
    screen: HomeScreen(),
  ),
  AppTab(
    label: 'Módulos',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
    screen: ModulesScreen(),
  ),
  AppTab(
    label: 'Horario',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month_rounded,
    screen: ScheduleScreen(),
  ),
  AppTab(
    label: 'Autores',
    icon: Icons.people_outline_rounded,
    selectedIcon: Icons.people_rounded,
    screen: AuthorsScreen(),
  ),
  AppTab(
    label: 'Perfil',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    screen: ProfileScreen(),
  ),
];

/// Pantalla principal con el menú inferior de 5 pestañas.
///
/// Usa un [IndexedStack] para que cada pestaña conserve su estado
/// (por ejemplo, la posición del scroll) al cambiar de pestaña.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [for (final tab in appTabs) tab.screen],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Theme.of(context).colorScheme.outline),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            for (final tab in appTabs)
              NavigationDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.selectedIcon),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}
