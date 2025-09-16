import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  final ValueChanged<int> onNav;
  const HomePage({super.key, required this.onNav});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.school),
            title: const Text('Kurse'),
            subtitle: const Text('Entdecke alle Lerneinheiten'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onNav(1), // -> Kurse
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Einstellungen'),
            subtitle: const Text('Thema, Textgrösse usw.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onNav(2), // -> Einstellungen
          ),
        ),
      ],
    );
  }
}
