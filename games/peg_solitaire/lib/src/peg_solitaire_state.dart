import 'package:game_engine/game_engine.dart';

class PegMove {
  final int fromRow;
  final int fromCol;
  final int overRow;
  final int overCol;
  final int toRow;
  final int toCol;

  const PegMove({
    required this.fromRow,
    required this.fromCol,
    required this.overRow,
    required this.overCol,
    required this.toRow,
    required this.toCol,
  });

  Map<String, dynamic> toJson() => {
    'fromRow': fromRow,
    'fromCol': fromCol,
    'overRow': overRow,
    'overCol': overCol,
    'toRow': toRow,
    'toCol': toCol,
  };

  factory PegMove.fromJson(Map<String, dynamic> json) => PegMove(
    fromRow: json['fromRow'] as int,
    fromCol: json['fromCol'] as int,
    overRow: json['overRow'] as int,
    overCol: json['overCol'] as int,
    toRow: json['toRow'] as int,
    toCol: json['toCol'] as int,
  );
}

class PegSolitaireState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<bool>> board;
  final int? selectedRow;
  final int? selectedCol;
  final int moveCount;
  final int pegsRemaining;
  final int totalPegs;
  final int boardSize;
  final List<List<bool>> validMask;
  final List<PegMove> movesHistory;

  PegSolitaireState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.board,
    this.selectedRow,
    this.selectedCol,
    required this.moveCount,
    required this.pegsRemaining,
    required this.totalPegs,
    required this.boardSize,
    required this.validMask,
    this.movesHistory = const [],
  });

  PegSolitaireState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<bool>>? board,
    int? selectedRow,
    int? selectedCol,
    int? moveCount,
    int? pegsRemaining,
    int? totalPegs,
    int? boardSize,
    List<List<bool>>? validMask,
    List<PegMove>? movesHistory,
  }) {
    return PegSolitaireState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      board: board ?? this.board,
      selectedRow: selectedRow ?? this.selectedRow,
      selectedCol: selectedCol ?? this.selectedCol,
      moveCount: moveCount ?? this.moveCount,
      pegsRemaining: pegsRemaining ?? this.pegsRemaining,
      totalPegs: totalPegs ?? this.totalPegs,
      boardSize: boardSize ?? this.boardSize,
      validMask: validMask ?? this.validMask,
      movesHistory: movesHistory ?? this.movesHistory,
    );
  }
}
