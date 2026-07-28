import 'game_difficulty_enum.dart';

class GameResult {
  final String gameId;
  final GameDifficultyEnum difficulty;
  final bool won;
  final int score;
  final Duration playTime;

  const GameResult({
    required this.gameId,
    required this.difficulty,
    required this.won,
    required this.score,
    required this.playTime,
  });

  Map<String, dynamic> toJson() => {
    'gameId': gameId,
    'difficulty': difficulty.name,
    'won': won,
    'score': score,
    'playTimeMs': playTime.inMilliseconds,
  };

  factory GameResult.fromJson(Map<String, dynamic> json) => GameResult(
    gameId: json['gameId'] as String,
    difficulty: GameDifficultyEnum.values.firstWhere(
      (d) => d.name == json['difficulty'],
    ),
    won: json['won'] as bool,
    score: json['score'] as int,
    playTime: Duration(milliseconds: json['playTimeMs'] as int),
  );
}
