import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'data/firestore_repository.dart';
import 'data/repository.dart';
import 'shell/app_shell.dart';
import 'pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LearnWebApp());
}

class LearnWebApp extends StatefulWidget {
  const LearnWebApp({super.key});

  @override
  State<LearnWebApp> createState() => _LearnWebAppState();
}

class _LearnWebAppState extends State<LearnWebApp> {
  late final Repository _repo;
  ThemeMode _themeMode = ThemeMode.system;
  double _textScale = 1.0;
  String? _userName;

  @override
  void initState() {
    super.initState();
    _repo = FirestoreRepository(); // Firestore-Repo verwenden
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0C7A6B)),
      useMaterial3: true,
    );
    final dark = ThemeData.dark(useMaterial3: true).copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0C7A6B),
        brightness: Brightness.dark,
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: dark,
      themeMode: _themeMode,

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(_textScale),
          ),
          child: child!,
        );
      },

      home: _userName == null
          ? LoginPage(
              onLoggedIn: (name) =>
                  setState(() => _userName = name.isEmpty ? 'Gast' : name),
            )
          : AppShell(
              repo: _repo,
              userName: _userName!,
              themeMode: _themeMode,
              textScale: _textScale,
              onThemeChanged: (m) => setState(() => _themeMode = m),
              onTextScale: (s) => setState(() => _textScale = s),
            ),
    );
  }
}
