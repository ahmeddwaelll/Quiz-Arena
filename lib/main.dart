import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/router/app_router.dart';
import 'core/sync/connectivity_service.dart';
import 'core/theme/theme_view_model.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/repositories/player_repository.dart';
import 'features/leaderboard/repositories/leaderboard_repository.dart';
import 'features/profile/repositories/profile_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    buildApp(
      preferences: preferences,
      firebaseAuth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    ),
  );
}

Widget buildApp({
  required SharedPreferences preferences,
  required FirebaseAuth firebaseAuth,
  required FirebaseFirestore firestore,
}) {
  final database = AppDatabase();
  final connectivity = ConnectivityService();
  final auth = AuthRepository(firebaseAuth, firestore, database);
  final players = PlayerRepository(firestore);
  final leaderboard = LeaderboardRepository(firestore);
  final profile = ProfileRepository(database, auth);
  final router = createAppRouter();

  return MultiProvider(
    providers: [
      Provider.value(value: database),
      Provider.value(value: connectivity),
      Provider.value(value: auth),
      Provider.value(value: players),
      Provider.value(value: leaderboard),
      Provider.value(value: profile),
      ChangeNotifierProvider(create: (_) => ThemeViewModel(preferences)),
    ],
    child: QuizArenaApp(router: router, database: database),
  );
}
