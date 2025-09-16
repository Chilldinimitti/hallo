import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // <-- für LogicalKeyboardKey
import '../data/repository.dart';
import '../pages/pages.dart';

class AppShell extends StatefulWidget {
  final Repository repo;
  final String userName;
  final ThemeMode themeMode;
  final double textScale;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<double> onTextScale;

  const AppShell({
    super.key,
    required this.repo,
    required this.userName,
    required this.themeMode,
    required this.textScale,
    required this.onThemeChanged,
    required this.onTextScale,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    // Nur Home, Kurse, Einstellungen
    final destinations = const [
      NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
      NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Kurse'),
      NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Einstellungen'),
    ];

    // --- Shortcuts & Actions Wrapper ---
    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        // STRG+0 -> Home
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.digit0): const _SwitchPageIntent(0),
        // STRG+1 -> Kurse
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.digit1): const _SwitchPageIntent(1),
        // STRG+2 -> Einstellungen
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.digit2): const _SwitchPageIntent(2),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _SwitchPageIntent: CallbackAction<_SwitchPageIntent>(
            onInvoke: (intent) {
              setState(() => index = intent.to);
              return null;
            },
          ),
        },
        child: Focus( 
          autofocus: true,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('MiniLearn'),
              actions: [
                Center(child: Text(' ${widget.userName}  ')),
                const SizedBox(width: 8),
              ],
            ),
            body: Row(
              children: [
                if (MediaQuery.of(context).size.width >= 900)
                  NavigationRail(
                    selectedIndex: index,
                    onDestinationSelected: (i) => setState(() => index = i),
                    labelType: NavigationRailLabelType.all,
                    destinations: destinations
                        .map((d) => NavigationRailDestination(
                              icon: d.icon,
                              selectedIcon: d.selectedIcon,
                              label: Text(d.label),
                            ))
                        .toList(),
                  ),
                Expanded(
                  child: IndexedStack(
                    index: index,
                    children: [
                      HomePage(onNav: (i) => setState(() => index = i)),
                      // onOpen brauchen wir nicht mehr; Dummy übergeben
                      CoursesPage(repo: widget.repo, onOpen: (_) {}),
                      SettingsPage(
                        themeMode: widget.themeMode,
                        textScale: widget.textScale,
                        onThemeChanged: widget.onThemeChanged,
                        onTextScale: widget.onTextScale,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: MediaQuery.of(context).size.width < 900
                ? NavigationBar(
                    selectedIndex: index,
                    onDestinationSelected: (i) => setState(() => index = i),
                    destinations: destinations,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _SwitchPageIntent extends Intent {
  final int to;
  const _SwitchPageIntent(this.to);
}
