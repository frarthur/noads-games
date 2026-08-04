import 'package:game_engine/game_engine.dart';

class FourTwoOneState extends GameState {
  @override
  final GameStatus status;

  @override
  final int score;

  @override
  Duration elapsedTime;

  final List<int> diceValues;
  final List<bool> lockedDice;
  final int rollsLeft;
  final int turnsPlayed;
  final List<String> history;
  final String? currentCombination;
  final bool isTwoPlayer;
  final int currentPlayer;
  final int player1Turns;
  final int player2Turns;
  final List<String> player1History;
  final List<String> player2History;
  final int player1Score;
  final int player2Score;
  final int totalTurns;
  final bool isRealDice;

  FourTwoOneState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.diceValues,
    required this.lockedDice,
    required this.rollsLeft,
    required this.turnsPlayed,
    required this.history,
    this.currentCombination,
    this.isTwoPlayer = false,
    this.currentPlayer = 1,
    this.player1Turns = 0,
    this.player2Turns = 0,
    List<String>? player1History,
    List<String>? player2History,
    this.player1Score = 0,
    this.player2Score = 0,
    this.totalTurns = 10,
    this.isRealDice = false,
  })  : player1History = player1History ?? [],
        player2History = player2History ?? [];

  FourTwoOneState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<int>? diceValues,
    List<bool>? lockedDice,
    int? rollsLeft,
    int? turnsPlayed,
    List<String>? history,
    String? currentCombination,
    bool? isTwoPlayer,
    int? currentPlayer,
    int? player1Turns,
    int? player2Turns,
    List<String>? player1History,
    List<String>? player2History,
    int? player1Score,
    int? player2Score,
    int? totalTurns,
    bool? isRealDice,
  }) {
    return FourTwoOneState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      diceValues: diceValues ?? this.diceValues,
      lockedDice: lockedDice ?? this.lockedDice,
      rollsLeft: rollsLeft ?? this.rollsLeft,
      turnsPlayed: turnsPlayed ?? this.turnsPlayed,
      history: history ?? this.history,
      currentCombination: currentCombination ?? this.currentCombination,
      isTwoPlayer: isTwoPlayer ?? this.isTwoPlayer,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      player1Turns: player1Turns ?? this.player1Turns,
      player2Turns: player2Turns ?? this.player2Turns,
      player1History: player1History ?? this.player1History,
      player2History: player2History ?? this.player2History,
      player1Score: player1Score ?? this.player1Score,
      player2Score: player2Score ?? this.player2Score,
      totalTurns: totalTurns ?? this.totalTurns,
      isRealDice: isRealDice ?? this.isRealDice,
    );
  }

  bool get canLock {
    if (rollsLeft <= 0) return false;
    final active = diceValues.where((v) => v > 0).toList();
    if (active.isEmpty) return false;
    if (active.length < diceValues.length) return false;
    final unique = active.toSet();
    return unique.length == active.length;
  }

  int get lockedCount => lockedDice.where((l) => l).length;
}
