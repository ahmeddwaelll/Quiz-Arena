import '../../../core/database/app_database.dart';
import '../../auth/repositories/auth_repository.dart';
import '../models/category_accuracy.dart';
import '../models/match_summary.dart';
import '../models/profile_stats.dart';

class ProfileRepository {
  ProfileRepository(this.database, this.auth);

  final AppDatabase database;
  final AuthRepository auth;

  // M9 replaces these empty results with queries for the active player.
  Future<ProfileStats> stats() async => const ProfileStats(
    gamesPlayed: 0,
    accuracyPercent: 0,
    bestStreak: 0,
    bestScore: 0,
  );

  Future<List<CategoryAccuracy>> categoryAccuracy() async => const [];

  Future<List<MatchSummary>> history({int limit = 50}) async => const [];
}
