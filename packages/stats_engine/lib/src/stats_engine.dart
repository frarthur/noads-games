import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'achievement.dart';
import 'game_result.dart';
import 'game_stats.dart';

class StatsEngine {
  static StatsEngine? _instance;

  static StatsEngine get instance {
    if (_instance == null) {
      throw StateError(
        'StatsEngine not initialized. Call StatsEngine.initialize() first.',
      );
    }
    return _instance!;
  }

  static Future<StatsEngine> initialize() async {
    _instance = await StatsEngine.create();
    await _instance!.registerDefaultAchievements();
    return _instance!;
  }

  static const String _statsKey = 'noads_game_stats';
  static const String _achievementsKey = 'noads_achievements';

  final SharedPreferences _prefs;

  StatsEngine._({required SharedPreferences prefs}) : _prefs = prefs;

  static Future<StatsEngine> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StatsEngine._(prefs: prefs);
  }

  Map<String, GameStats> _loadAllStats() {
    final json = _prefs.getString(_statsKey);
    if (json == null) return {};
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    return decoded.map(
      (key, value) =>
          MapEntry(key, GameStats.fromJson(value as Map<String, dynamic>)),
    );
  }

  Future<void> _saveAllStats(Map<String, GameStats> stats) async {
    final json = jsonEncode(
      stats.map((key, value) => MapEntry(key, value.toJson())),
    );
    await _prefs.setString(_statsKey, json);
  }

  Future<void> recordGamePlayed(GameResult result) async {
    final stats = _loadAllStats();
    final existing =
        stats[result.gameId] ??
        GameStats(gameId: result.gameId, lastPlayed: DateTime.now());

    final updated = existing.copyWith(
      gamesPlayed: existing.gamesPlayed + 1,
      gamesWon: result.won ? existing.gamesWon + 1 : existing.gamesWon,
      totalPlayTime: existing.totalPlayTime + result.playTime,
      bestScore: result.score > existing.bestScore
          ? result.score
          : existing.bestScore,
      currentStreak: result.won ? existing.currentStreak + 1 : 0,
      bestStreak: result.won && existing.currentStreak + 1 > existing.bestStreak
          ? existing.currentStreak + 1
          : existing.bestStreak,
      lastPlayed: DateTime.now(),
    );

    stats[result.gameId] = updated;
    await _saveAllStats(stats);
  }

  GameStats getStats(String gameId) {
    final stats = _loadAllStats();
    return stats[gameId] ??
        GameStats(gameId: gameId, lastPlayed: DateTime(2000));
  }

  List<GameStats> getAllStats() {
    return _loadAllStats().values.toList();
  }

  List<Achievement> _loadAchievements() {
    final json = _prefs.getString(_achievementsKey);
    if (json == null) return [];
    final decoded = jsonDecode(json) as List<dynamic>;
    return decoded
        .map((e) => Achievement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveAchievements(List<Achievement> achievements) async {
    final json = jsonEncode(achievements.map((a) => a.toJson()).toList());
    await _prefs.setString(_achievementsKey, json);
  }

  Future<Achievement?> unlockAchievement(String achievementId) async {
    final achievements = _loadAchievements();
    final index = achievements.indexWhere((a) => a.id == achievementId);
    if (index == -1) return null;
    if (achievements[index].unlocked) return achievements[index];
    final unlocked = achievements[index].unlock();
    achievements[index] = unlocked;
    await _saveAchievements(achievements);
    return unlocked;
  }

  List<Achievement> getAchievements() {
    return _loadAchievements();
  }

  Future<void> registerAchievement(Achievement achievement) async {
    final achievements = _loadAchievements();
    if (achievements.any((a) => a.id == achievement.id)) return;
    achievements.add(achievement);
    await _saveAchievements(achievements);
  }

  Future<void> registerDefaultAchievements() async {
    for (final gameId in [
      'snake',
      'tetris',
      '2048',
      'sudoku',
      'memory',
      'binary_puzzle',
      'minesweeper',
      'hitori',
      'futoshiki',
      'numberlink',
      'skyscrapers',
    ]) {
      await _registerIfMissing(
        id: '${gameId}_first_win',
        title: 'Première victoire',
        desc: 'Gagner une première partie',
      );
      await _registerIfMissing(
        id: '${gameId}_5_wins',
        title: '5 victoires',
        desc: 'Gagner 5 parties',
      );
      await _registerIfMissing(
        id: '${gameId}_10_wins',
        title: '10 victoires',
        desc: 'Gagner 10 parties',
      );
      await _registerIfMissing(
        id: '${gameId}_streak_3',
        title: 'En série',
        desc: 'Gagner 3 parties d\'affilée',
      );
      await _registerIfMissing(
        id: '${gameId}_50_games',
        title: '50 parties',
        desc: 'Jouer 50 parties',
      );
    }
    await _registerIfMissing(
      id: 'global_100_games',
      title: 'Centenaire',
      desc: 'Jouer 100 parties au total',
    );
    await _registerIfMissing(
      id: 'global_50_wins',
      title: 'Collectionneur de victoires',
      desc: 'Gagner 50 parties au total',
    );
  }

  Future<void> _registerIfMissing({
    required String id,
    required String title,
    required String desc,
  }) async {
    final achievements = _loadAchievements();
    if (achievements.any((a) => a.id == id)) return;
    achievements.add(
      Achievement(id: id, titleKey: title, descriptionKey: desc),
    );
    await _saveAchievements(achievements);
  }

  Future<List<Achievement>> checkAndUnlockAchievements(String gameId) async {
    final unlocked = <Achievement>[];
    final gs = getStats(gameId);

    if (gs.gamesWon >= 1) {
      final a = await unlockAchievement('${gameId}_first_win');
      if (a != null) unlocked.add(a);
    }
    if (gs.gamesWon >= 5) {
      final a = await unlockAchievement('${gameId}_5_wins');
      if (a != null) unlocked.add(a);
    }
    if (gs.gamesWon >= 10) {
      final a = await unlockAchievement('${gameId}_10_wins');
      if (a != null) unlocked.add(a);
    }
    if (gs.currentStreak >= 3) {
      final a = await unlockAchievement('${gameId}_streak_3');
      if (a != null) unlocked.add(a);
    }
    if (gs.gamesPlayed >= 50) {
      final a = await unlockAchievement('${gameId}_50_games');
      if (a != null) unlocked.add(a);
    }

    final allStats = getAllStats();
    final totalPlayed = allStats.fold<int>(0, (sum, s) => sum + s.gamesPlayed);
    final totalWon = allStats.fold<int>(0, (sum, s) => sum + s.gamesWon);

    if (totalPlayed >= 100) {
      final a = await unlockAchievement('global_100_games');
      if (a != null) unlocked.add(a);
    }
    if (totalWon >= 50) {
      final a = await unlockAchievement('global_50_wins');
      if (a != null) unlocked.add(a);
    }

    return unlocked;
  }
}
