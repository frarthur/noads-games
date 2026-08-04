import 'package:game_engine/game_engine.dart';

enum CellState { hidden, safe, bomb }

class BomberState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<CellState>> grid;
  final int gridSize;
  final int bombCount;
  final int revealedCount;
  final int bet;
  final double multiplier;
  final int balance;
  final bool isAlive;
  final int? winAmount;

  BomberState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.grid,
    required this.gridSize,
    required this.bombCount,
    required this.revealedCount,
    required this.bet,
    required this.multiplier,
    required this.balance,
    required this.isAlive,
    this.winAmount,
  });

  BomberState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<CellState>>? grid,
    int? gridSize,
    int? bombCount,
    int? revealedCount,
    int? bet,
    double? multiplier,
    int? balance,
    bool? isAlive,
    int? winAmount,
    bool clearWin = false,
  }) {
    return BomberState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      grid: grid ?? this.grid,
      gridSize: gridSize ?? this.gridSize,
      bombCount: bombCount ?? this.bombCount,
      revealedCount: revealedCount ?? this.revealedCount,
      bet: bet ?? this.bet,
      multiplier: multiplier ?? this.multiplier,
      balance: balance ?? this.balance,
      isAlive: isAlive ?? this.isAlive,
      winAmount: clearWin ? null : (winAmount ?? this.winAmount),
    );
  }
}
