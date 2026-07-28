import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../tetris_game.dart';
import '../tetris_state.dart';

class TetrisScreen extends StatefulWidget {
  final TetrisGame game;

  const TetrisScreen({super.key, required this.game});

  @override
  State<TetrisScreen> createState() => _TetrisScreenState();
}

class _TetrisScreenState extends State<TetrisScreen> {
  StreamSubscription<GameState>? _subscription;
  late TetrisState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = TetrisState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: List.generate(TetrisGame.rows, (_) => List.filled(TetrisGame.cols, null)),
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) setState(() {
        _currentState = s as TetrisState;
        _showPause = false;
      });
    });
    widget.game.init();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameScreenWrapper(
      title: 'Tetris',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          GestureDetector(
            onTap: () => widget.game.rotate(),
            onHorizontalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0) > 0) {
                widget.game.moveRight();
              } else {
                widget.game.moveLeft();
              }
            },
            onVerticalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0) > 0) {
                widget.game.hardDrop();
              } else {
                widget.game.moveDown();
              }
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cellSize = (constraints.maxWidth / TetrisGame.cols)
                    .clamp(0.0, 30.0);
                return Center(
                  child: CustomPaint(
                    size: Size(
                      cellSize * TetrisGame.cols,
                      cellSize * TetrisGame.rows,
                    ),
                    painter: _TetrisPainter(
                      state: _currentState,
                      cellSize: cellSize,
                    ),
                  ),
                );
              },
            ),
          ),
          if (_currentState.status == GameStatus.idle)
            Center(
              child: ElevatedButton.icon(
                onPressed: () => widget.game.start(),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Jouer'),
              ),
            ),
          if (_showPause)
            GamePauseOverlay(
              onResume: () {
                widget.game.resume();
                setState(() => _showPause = false);
              },
              onRestart: () {
                widget.game.start();
                setState(() => _showPause = false);
              },
              onQuit: () {
                widget.game.dispose();
                Navigator.of(context).pop();
              },
            ),
          if (_currentState.status == GameStatus.lost)
            GameOverOverlay(
              won: false,
              score: _currentState.score,
              onRestart: () => widget.game.start(),
              onQuit: () {
                widget.game.dispose();
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}

class _TetrisPainter extends CustomPainter {
  final TetrisState state;
  final double cellSize;

  _TetrisPainter({required this.state, required this.cellSize});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.grey.shade900;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    for (var y = 0; y < state.board.length; y++) {
      for (var x = 0; x < state.board[y].length; x++) {
        final color = state.board[y][x];
        if (color != null) {
          final paint = Paint()..color = color;
          canvas.drawRect(
            Rect.fromLTWH(x * cellSize + 1, y * cellSize + 1, cellSize - 2, cellSize - 2),
            paint,
          );
        }
      }
    }

    if (state.currentPiece != null && state.currentPieceColor != null) {
      final paint = Paint()..color = state.currentPieceColor!;
      for (var y = 0; y < state.currentPiece!.length; y++) {
        for (var x = 0; x < state.currentPiece![y].length; x++) {
          if (state.currentPiece![y][x] != 0) {
            final px = (state.currentX + x) * cellSize + 1;
            final py = (state.currentY + y) * cellSize + 1;
            canvas.drawRect(
              Rect.fromLTWH(px, py, cellSize - 2, cellSize - 2),
              paint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TetrisPainter oldDelegate) => true;
}
