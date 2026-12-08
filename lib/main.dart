import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  final router = createAppRouter();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeViewModel(preferences),
      child: QuizArenaApp(router: router),
    ),
  );
}
