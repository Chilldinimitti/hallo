import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  final ThemeMode themeMode;
  final double textScale;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<double> onTextScale;

  const SettingsPage({
    super.key,
    required this.themeMode,
    required this.textScale,
    required this.onThemeChanged,
    required this.onTextScale,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      SwitchListTile(
        title: const Text('Dark Mode'),
        value: themeMode == ThemeMode.dark,
        onChanged: (v) => onThemeChanged(v ? ThemeMode.dark : ThemeMode.light),
      ),
      ListTile(
        title: const Text('Textgrösse'),
        subtitle: Slider(
          value: textScale,
          min: 0.8,
          max: 1.4,
          divisions: 6,
          label: textScale.toStringAsFixed(1),
          onChanged: onTextScale,
        ),
      ),
    ]);
  }
}
