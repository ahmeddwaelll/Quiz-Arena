import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme_view_model.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/repositories/player_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connect to our Firebase project before the app starts.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final preferences = await SharedPreferences.getInstance();

  // One repository for the whole app, so every page shares the signed-in player.
  final authRepository = AuthRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );

  final router = createAppRouter();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: authRepository),
        Provider.value(value: PlayerRepository(FirebaseFirestore.instance)),
        ChangeNotifierProvider(create: (_) => ThemeViewModel(preferences)),
      ],
      child: QuizArenaApp(router: router),
    ),
  );
}
