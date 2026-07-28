import 'dart:ui';

import 'package:game_engine/game_engine.dart';

class TetrisState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<Color?>> board;
  final List<List<int>>? currentPiece;
  final Color? currentPieceColor;
  final int currentX;
  final int currentY;
  final int? linesCleared;
  final int level;

  const TetrisState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.board,
    this.currentPiece,
    this.currentPieceColor,
    this.currentX = 0,
    this.currentY = 0,
    this.linesCleared,
    this.level = 1,
  });

  TetrisState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<Color?>>? board,
    List<List<int>>? currentPiece,
    Color? currentPieceColor,
    int? currentX,
    int? currentY,
    int? linesCleared,
    int? level,
  }) {
    return TetrisState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      board: board ?? this.board,
      currentPiece: currentPiece ?? this.currentPiece,
      currentPieceColor: currentPieceColor ?? this.currentPieceColor,
      currentX: currentX ?? this.currentX,
      currentY: currentY ?? this.currentY,
      linesCleared: linesCleared ?? this.linesCleared,
      level: level ?? this.level,
    );
  }
}
