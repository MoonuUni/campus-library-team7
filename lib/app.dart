import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme_controller.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/register_screen.dart';

class CampusLibraryApp extends StatelessWidget {
  const CampusLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thư viện trường',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: context.watch<ThemeController>().mode,
      // Screens that need an argument (book, user) use MaterialPageRoute.
      routes: {
        '/': (_) => const AuthGate(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
      },
    );
  }
}
