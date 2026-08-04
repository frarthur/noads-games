import 'package:game_engine/game_engine.dart';

enum RouletteBetType {
  straight,
  split,
  street,
  corner,
  red,
  black,
  odd,
  even,
  low,
  high,
  dozen1,
  dozen2,
  dozen3,
  column1,
  column2,
  column3,
}

class RouletteBet {
  final RouletteBetType type;
  final int amount;
  final List<int> numbers;

  const RouletteBet({
    required this.type,
    required this.amount,
    required this.numbers,
  });
}

class RouletteState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<RouletteBet> bets;
  final int balance;
  final int? lastResult;
  final bool isSpinning;
  final int? winAmount;
  final List<int> winningNumbers;

  RouletteState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.bets,
    required this.balance,
    this.lastResult,
    required this.isSpinning,
    this.winAmount,
    required this.winningNumbers,
  });

  int get totalBet => bets.fold(0, (sum, b) => sum + b.amount);

  RouletteState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<RouletteBet>? bets,
    int? balance,
    int? lastResult,
    bool? isSpinning,
    int? winAmount,
    List<int>? winningNumbers,
    bool clearLastResult = false,
    bool clearWinAmount = false,
    bool clearWinningNumbers = false,
  }) {
    return RouletteState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      bets: bets ?? this.bets,
      balance: balance ?? this.balance,
      lastResult: clearLastResult ? null : (lastResult ?? this.lastResult),
      isSpinning: isSpinning ?? this.isSpinning,
      winAmount: clearWinAmount ? null : (winAmount ?? this.winAmount),
      winningNumbers: clearWinningNumbers
          ? []
          : (winningNumbers ?? this.winningNumbers),
    );
  }
}
