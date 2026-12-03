import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../account/about_screen.dart';
import '../account/auth_model.dart';
import '../account/login_screen.dart';
import '../account/settings_model.dart';
import '../account/settings_screen.dart';
import 'home_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;

    return MaterialApp(
      title: 'Curator',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      // the first screen depends on the stored token
      home: signedIn ? const HomeScreen() : const LoginScreen(),
      routes: {
        Routes.settings: (_) => const SettingsScreen(),
        Routes.about: (_) => const AboutScreen(),
      },
    );
  }
}
