import 'package:flutter/material.dart';

import 'data/repository.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class SteakCornerApp extends StatefulWidget {
  const SteakCornerApp({super.key});

  @override
  State<SteakCornerApp> createState() => _SteakCornerAppState();
}

class _SteakCornerAppState extends State<SteakCornerApp> {
  // Swap DemoRepository for a Firestore-backed repository when the backend is ready.
  final AppState _state = AppState(DemoRepository());

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: _state,
      child: MaterialApp(
        title: 'Steak Corner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const SplashScreen(),
      ),
    );
  }
}
