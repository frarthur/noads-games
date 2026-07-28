class GameStats {
  final String gameId;
  final int gamesPlayed;
  final int gamesWon;
  final Duration totalPlayTime;
  final int bestScore;
  final int currentStreak;
  final int bestStreak;
  final DateTime lastPlayed;

  const GameStats({
    required this.gameId,
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    this.totalPlayTime = Duration.zero,
    this.bestScore = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    required this.lastPlayed,
  });

  double get winRate => gamesPlayed > 0 ? gamesWon / gamesPlayed : 0.0;

  GameStats copyWith({
    String? gameId,
    int? gamesPlayed,
    int? gamesWon,
    Duration? totalPlayTime,
    int? bestScore,
    int? currentStreak,
    int? bestStreak,
    DateTime? lastPlayed,
  }) {
    return GameStats(
      gameId: gameId ?? this.gameId,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      gamesWon: gamesWon ?? this.gamesWon,
      totalPlayTime: totalPlayTime ?? this.totalPlayTime,
      bestScore: bestScore ?? this.bestScore,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastPlayed: lastPlayed ?? this.lastPlayed,
    );
  }

  Map<String, dynamic> toJson() => {
    'gameId': gameId,
    'gamesPlayed': gamesPlayed,
    'gamesWon': gamesWon,
    'totalPlayTimeMs': totalPlayTime.inMilliseconds,
    'bestScore': bestScore,
    'currentStreak': currentStreak,
    'bestStreak': bestStreak,
    'lastPlayed': lastPlayed.toIso8601String(),
  };

  factory GameStats.fromJson(Map<String, dynamic> json) => GameStats(
    gameId: json['gameId'] as String,
    gamesPlayed: json['gamesPlayed'] as int,
    gamesWon: json['gamesWon'] as int,
    totalPlayTime: Duration(milliseconds: json['totalPlayTimeMs'] as int),
    bestScore: json['bestScore'] as int,
    currentStreak: json['currentStreak'] as int,
    bestStreak: json['bestStreak'] as int,
    lastPlayed: DateTime.parse(json['lastPlayed'] as String),
  );
}
