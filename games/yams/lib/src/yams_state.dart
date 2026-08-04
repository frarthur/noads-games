import 'package:game_engine/game_engine.dart';

class YamsState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<int> diceValues;
  final List<bool> lockedDice;
  final int rollsLeft;
  final Map<String, int?> scores;
  final int bonus;
  final int totalScore;
  final bool isTwoPlayer;
  final int currentPlayer;
  final Map<String, int?> player1Scores;
  final Map<String, int?> player2Scores;
  final int player1Total;
  final int player2Total;
  final int player1Bonus;
  final int player2Bonus;
  final bool isRealDice;
  final List<String> playerNames;
  final List<Map<String, int?>> allPlayerScores;

  YamsState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.diceValues,
    required this.lockedDice,
    required this.rollsLeft,
    required this.scores,
    required this.bonus,
    required this.totalScore,
    this.isTwoPlayer = false,
    this.currentPlayer = 1,
    Map<String, int?>? player1Scores,
    Map<String, int?>? player2Scores,
    this.player1Total = 0,
    this.player2Total = 0,
    this.player1Bonus = 0,
    this.player2Bonus = 0,
    this.isRealDice = false,
    List<String>? playerNames,
    List<Map<String, int?>>? allPlayerScores,
  })  : player1Scores = player1Scores ?? {},
        player2Scores = player2Scores ?? {},
        playerNames = playerNames ?? ['Joueur 1'],
        allPlayerScores = allPlayerScores ?? [{}];

  factory YamsState.buildRealDice({
    required GameStatus status,
    required Duration elapsedTime,
    required List<String> playerNames,
    required List<Map<String, int?>> allPlayerScores,
  }) {
    return YamsState(
      status: status,
      score: 0,
      elapsedTime: elapsedTime,
      diceValues: List.filled(5, -1),
      lockedDice: List.filled(5, false),
      rollsLeft: 3,
      scores: {},
      bonus: 0,
      totalScore: 0,
      isRealDice: true,
      playerNames: playerNames,
      allPlayerScores: allPlayerScores,
    );
  }

  YamsState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<int>? diceValues,
    List<bool>? lockedDice,
    int? rollsLeft,
    Map<String, int?>? scores,
    int? bonus,
    int? totalScore,
    bool? isTwoPlayer,
    int? currentPlayer,
    Map<String, int?>? player1Scores,
    Map<String, int?>? player2Scores,
    int? player1Total,
    int? player2Total,
    int? player1Bonus,
    int? player2Bonus,
    bool? isRealDice,
    List<String>? playerNames,
    List<Map<String, int?>>? allPlayerScores,
  }) {
    return YamsState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      diceValues: diceValues ?? this.diceValues,
      lockedDice: lockedDice ?? this.lockedDice,
      rollsLeft: rollsLeft ?? this.rollsLeft,
      scores: scores ?? this.scores,
      bonus: bonus ?? this.bonus,
      totalScore: totalScore ?? this.totalScore,
      isTwoPlayer: isTwoPlayer ?? this.isTwoPlayer,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      player1Scores: player1Scores ?? this.player1Scores,
      player2Scores: player2Scores ?? this.player2Scores,
      player1Total: player1Total ?? this.player1Total,
      player2Total: player2Total ?? this.player2Total,
      player1Bonus: player1Bonus ?? this.player1Bonus,
      player2Bonus: player2Bonus ?? this.player2Bonus,
      isRealDice: isRealDice ?? this.isRealDice,
      playerNames: playerNames ?? this.playerNames,
      allPlayerScores: allPlayerScores ?? this.allPlayerScores,
    );
  }
}
