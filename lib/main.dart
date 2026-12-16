import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/database/app_database.dart';
import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/sync/connectivity_service.dart';
import 'core/sync/sync_service.dart';
import 'core/theme/theme_view_model.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/repositories/player_repository.dart';
import 'features/challenges/repositories/challenge_repository.dart';
import 'features/game/repositories/category_repository.dart';
import 'features/game/repositories/match_repository.dart';
import 'features/game/repositories/question_repository.dart';
import 'features/home/repositories/home_repository.dart';
import 'features/leaderboard/repositories/leaderboard_repository.dart';
import 'features/packs/repositories/pack_repository.dart';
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
  final challenges = ChallengeRepository(firestore);
  final matches = MatchRepository(database, auth);
  final packs = PackRepository(database, firestore, auth, players);
  final dio = createDio(AppConfig.fromEnvironment());
  final categories = CategoryRepository(dio, database);
  final questions = QuestionRepository(dio, database, challenges, packs);
  final home = HomeRepository(database, auth);
  // Uploads games saved offline now and whenever the connection comes back.
  final sync = SyncService(
    database,
    connectivity,
    leaderboard,
    challenges,
    matches,
    auth,
  )..start();
  final router = createAppRouter();

  return MultiProvider(
    providers: [
      Provider.value(value: database),
      Provider.value(value: connectivity),
      Provider.value(value: auth),
      Provider.value(value: players),
      Provider.value(value: leaderboard),
      Provider.value(value: profile),
      Provider.value(value: challenges),
      Provider.value(value: matches),
      Provider.value(value: packs),
      Provider.value(value: categories),
      Provider.value(value: questions),
      Provider.value(value: home),
      Provider.value(value: sync),
      ChangeNotifierProvider(create: (_) => ThemeViewModel(preferences)),
    ],
    child: QuizArenaApp(router: router, database: database),
  );
}
