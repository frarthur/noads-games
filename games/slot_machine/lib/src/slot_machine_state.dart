import 'package:game_engine/game_engine.dart';

class SlotMachineState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<int> reels;
  final int bet;
  final int balance;
  final bool isSpinning;
  final String? resultMessage;

  SlotMachineState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.reels,
    required this.bet,
    required this.balance,
    required this.isSpinning,
    this.resultMessage,
  });

  SlotMachineState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<int>? reels,
    int? bet,
    int? balance,
    bool? isSpinning,
    String? resultMessage,
    bool clearResult = false,
  }) {
    return SlotMachineState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      reels: reels ?? this.reels,
      bet: bet ?? this.bet,
      balance: balance ?? this.balance,
      isSpinning: isSpinning ?? this.isSpinning,
      resultMessage: clearResult ? null : (resultMessage ?? this.resultMessage),
    );
  }
}
