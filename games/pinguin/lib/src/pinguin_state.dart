import 'package:game_engine/game_engine.dart';

class PinguinState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final int currentBlock;
  final int bet;
  final int balance;
  final bool isPlaying;
  final bool cashedOut;
  final double multiplier;
  final bool crashed;
  final int? winAmount;

  PinguinState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.currentBlock,
    required this.bet,
    required this.balance,
    required this.isPlaying,
    required this.cashedOut,
    required this.multiplier,
    required this.crashed,
    this.winAmount,
  });

  PinguinState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    int? currentBlock,
    int? bet,
    int? balance,
    bool? isPlaying,
    bool? cashedOut,
    double? multiplier,
    bool? crashed,
    int? winAmount,
    bool clearWin = false,
  }) {
    return PinguinState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      currentBlock: currentBlock ?? this.currentBlock,
      bet: bet ?? this.bet,
      balance: balance ?? this.balance,
      isPlaying: isPlaying ?? this.isPlaying,
      cashedOut: cashedOut ?? this.cashedOut,
      multiplier: multiplier ?? this.multiplier,
      crashed: crashed ?? this.crashed,
      winAmount: clearWin ? null : (winAmount ?? this.winAmount),
    );
  }
}
