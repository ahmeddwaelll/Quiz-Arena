import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/theme/theme_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  // Use the shared router once the navigation foundation lands.
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const Scaffold())],
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeViewModel(preferences),
      child: QuizArenaApp(router: router),
    ),
  );
}
