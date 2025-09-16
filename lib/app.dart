import 'package:flutter/material.dart';
import 'data/repository.dart';
import 'data/firestore_repository.dart';
import 'pages/pages.dart';
import 'shell/app_shell.dart';

class MiniLearnApp extends StatefulWidget {
  const MiniLearnApp({super.key});
  @override
  State<MiniLearnApp> createState() => _MiniLearnAppState();
}

class _MiniLearnAppState extends State<MiniLearnApp> {
  ThemeMode _themeMode = ThemeMode.system;
  double _textScale = 1.0;
  late final Repository repo;

  @override
  void initState() {
    super.initState();
    final fs = FirestoreRepository();
    // Optional beim ersten Start befüllen
    // ignore: discarded_futures
    fs.seedIfEmpty();
    repo = fs;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiniLearn',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorSchemeSeed: Colors.teal),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: _textScale),
        child: child!,
      ),
      home: AppShell(
        repo: repo,
        userName: 'Gast',
        themeMode: _themeMode,
        textScale: _textScale,
        onThemeChanged: (m) => setState(() => _themeMode = m),
        onTextScale: (s) => setState(() => _textScale = s),
      ),
    );
  }
}
