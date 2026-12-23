import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/theme_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    runApp(_SetupErrorApp(message: '$e'));
    return;
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeController(),
      child: const CampusLibraryApp(),
    ),
  );
}

/// Shown instead of a blank screen when Firebase is not configured.
class _SetupErrorApp extends StatelessWidget {
  final String message;

  const _SetupErrorApp({required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Không khởi tạo được Firebase.\n\n$message\n\n'
              'Xem mục "Cài đặt" trong README.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
