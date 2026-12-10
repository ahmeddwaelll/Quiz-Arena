import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme_view_model.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connect to our Firebase project before the app starts (Lab 5).
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final preferences = await SharedPreferences.getInstance();

  final router = createAppRouter();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeViewModel(preferences),
      child: QuizArenaApp(router: router),
    ),
  );
}
