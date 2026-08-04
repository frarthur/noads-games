import 'package:game_engine/game_engine.dart';

class TwelveThirtyState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<int> dice;
  final List<bool> kept;
  final List<bool> locked;
  final int playerHP;
  final int cpuHP;
  final bool isPlayerTurn;
  final bool? playLow;
  final bool isPenaltyPhase;
  final int targetValue;
  final int penaltyCount;
  final String? message;
  final bool allDiceKept;
  final int roundScore;

  TwelveThirtyState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.dice,
    required this.kept,
    List<bool>? locked,
    this.playerHP = 30,
    this.cpuHP = 30,
    this.isPlayerTurn = true,
    this.playLow,
    this.isPenaltyPhase = false,
    this.targetValue = 0,
    this.penaltyCount = 0,
    this.message,
    this.allDiceKept = false,
    this.roundScore = 0,
  }) : locked = locked ?? List.filled(6, false);

  TwelveThirtyState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<int>? dice,
    List<bool>? kept,
    List<bool>? locked,
    int? playerHP,
    int? cpuHP,
    bool? isPlayerTurn,
    bool? playLow,
    bool? clearPlayLow,
    bool? isPenaltyPhase,
    int? targetValue,
    int? penaltyCount,
    String? message,
    bool? clearMessage,
    bool? allDiceKept,
    int? roundScore,
  }) {
    return TwelveThirtyState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      dice: dice ?? this.dice,
      kept: kept ?? this.kept,
      locked: locked ?? this.locked,
      playerHP: playerHP ?? this.playerHP,
      cpuHP: cpuHP ?? this.cpuHP,
      isPlayerTurn: isPlayerTurn ?? this.isPlayerTurn,
      playLow: clearPlayLow == true ? null : (playLow ?? this.playLow),
      isPenaltyPhase: isPenaltyPhase ?? this.isPenaltyPhase,
      targetValue: targetValue ?? this.targetValue,
      penaltyCount: penaltyCount ?? this.penaltyCount,
      message: clearMessage == true ? null : (message ?? this.message),
      allDiceKept: allDiceKept ?? this.allDiceKept,
      roundScore: roundScore ?? this.roundScore,
    );
  }

  int get diceSum => dice.fold(0, (a, b) => a + b);

  int get keptSum {
    int sum = 0;
    for (int i = 0; i < dice.length; i++) {
      if (kept[i]) sum += dice[i];
    }
    return sum;
  }

  bool get goalReached {
    if (playLow == null) return false;
    return playLow! ? keptSum <= 12 : keptSum >= 30;
  }

  Map<String, dynamic> toJson() => {
    'score': score,
    'elapsedMs': elapsedTime.inMilliseconds,
    'dice': dice,
    'kept': kept,
    'playerHP': playerHP,
    'cpuHP': cpuHP,
    'isPlayerTurn': isPlayerTurn,
    'playLow': playLow,
    'isPenaltyPhase': isPenaltyPhase,
    'targetValue': targetValue,
    'penaltyCount': penaltyCount,
    'message': message,
    'allDiceKept': allDiceKept,
    'roundScore': roundScore,
  };

  factory TwelveThirtyState.fromJson(Map<String, dynamic> json) =>
      TwelveThirtyState(
        status: GameStatus.idle,
        score: json['score'] as int,
        elapsedTime: Duration(milliseconds: json['elapsedMs'] as int),
        dice: List<int>.from(json['dice'] as List),
        kept: List<bool>.from(json['kept'] as List),
        playerHP: json['playerHP'] as int,
        cpuHP: json['cpuHP'] as int,
        isPlayerTurn: json['isPlayerTurn'] as bool,
        playLow: json['playLow'] as bool?,
        isPenaltyPhase: json['isPenaltyPhase'] as bool,
        targetValue: json['targetValue'] as int,
        penaltyCount: json['penaltyCount'] as int,
        message: json['message'] as String?,
        allDiceKept: json['allDiceKept'] as bool,
        roundScore: json['roundScore'] as int,
      );
}
