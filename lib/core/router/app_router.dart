import 'package:go_router/go_router.dart';

import '../../features/auth/views/forgot_password_page.dart';
import '../../features/auth/views/login_page.dart';
import '../../features/auth/views/register_page.dart';
import '../../features/auth/views/splash_page.dart';
import '../../features/game/models/game_config.dart';
import '../../features/game/models/game_result.dart';
import '../../features/game/views/game_setup_page.dart';
import '../../features/game/views/question_page.dart';
import '../../features/game/views/results_page.dart';
import '../../features/home/views/home_page.dart';
import '../../features/leaderboard/views/leaderboard_page.dart';
import '../../features/packs/models/question_pack.dart';
import '../../features/packs/views/pack_editor_page.dart';
import '../../features/packs/views/packs_page.dart';
import '../../features/profile/views/profile_page.dart';
import '../../features/settings/views/settings_page.dart';
import 'app_routes.dart';
import 'main_shell.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.leaderboard,
                builder: (context, state) => const LeaderboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.packs,
                builder: (context, state) => const PacksPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.packEditor,
        builder: (context, state) =>
            PackEditorPage(pack: state.extra as QuestionPack?),
      ),
      GoRoute(
        path: AppRoutes.gameSetup,
        builder: (context, state) => GameSetupPage(
          initialMode: state.extra as GameMode? ?? GameMode.solo,
        ),
      ),
      GoRoute(
        path: AppRoutes.question,
        builder: (context, state) =>
            QuestionPage(config: state.extra as GameConfig),
      ),
      GoRoute(
        path: AppRoutes.results,
        builder: (context, state) =>
            ResultsPage(result: state.extra as GameResult),
      ),
    ],
  );
}