import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../snake_game.dart';
import '../snake_state.dart';

class SnakeScreen extends StatefulWidget {
  final SnakeGame game;

  const SnakeScreen({super.key, required this.game});

  @override
  State<SnakeScreen> createState() => _SnakeScreenState();
}

class _SnakeScreenState extends State<SnakeScreen> {
  StreamSubscription<GameState>? _subscription;
  final FocusNode _focusNode = FocusNode();
  SnakeState _currentState = SnakeState(
    status: GameStatus.idle,
    score: 0,
    elapsedTime: Duration.zero,
    snake: [],
    food: const Point(0, 0),
    direction: Direction.right,
  );
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
    _subscription = widget.game.stateStream.listen((state) {
      if (mounted) {
        setState(() {
          _currentState = state as SnakeState;
          _showPause = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _subscription?.cancel();
    super.dispose();
  }

  void _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      widget.game.changeDirection(Direction.up);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      widget.game.changeDirection(Direction.down);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      widget.game.changeDirection(Direction.left);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      widget.game.changeDirection(Direction.right);
    }
  }

  void _swipe(DragEndDetails details) {
    final v = details.primaryVelocity ?? 0;
    final absV = v.abs();
    if (absV < 100) return;
    if (v > 0) {
      widget.game.changeDirection(Direction.down);
    } else {
      widget.game.changeDirection(Direction.up);
    }
  }

  void _hSwipe(DragEndDetails details) {
    final v = details.primaryVelocity ?? 0;
    final absV = v.abs();
    if (absV < 100) return;
    if (v > 0) {
      widget.game.changeDirection(Direction.right);
    } else {
      widget.game.changeDirection(Direction.left);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: _onKey,
      child: GameScreenWrapper(
        title: 'Snake',
        scoreWidget: GameScoreDisplay(score: _currentState.score),
        onPause: () {
          widget.game.pause();
          setState(() => _showPause = true);
        },
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final cellSize =
                    (constraints.maxWidth / _currentState.gridWidth).clamp(
                      0.0,
                      40.0,
                    );
                return Center(
                  child: CustomPaint(
                    size: Size(
                      cellSize * _currentState.gridWidth,
                      cellSize * _currentState.gridHeight,
                    ),
                    painter: _SnakePainter(
                      state: _currentState,
                      cellSize: cellSize,
                    ),
                  ),
                );
              },
            ),
            if (_showPause)
              GamePauseOverlay(
                pauseLabel: 'Pause',
                resumeLabel: 'Reprendre',
                restartLabel: 'Recommencer',
                quitLabel: 'Quitter',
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
                victoryLabel: 'Victoire !',
                gameOverLabel: 'Partie terminée',
                scoreLabel: 'Score',
                playAgainLabel: 'Rejouer',
                quitLabel: 'Quitter',
                onRestart: () {
                  widget.game.start();
                },
                onQuit: () {
                  widget.game.dispose();
                  Navigator.of(context).pop();
                },
              ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragEnd: _swipe,
              onHorizontalDragEnd: _hSwipe,
            ),
          ),
          ],
        ),
      ),
    );
  }
}

class _SnakePainter extends CustomPainter {
  final SnakeState state;
  final double cellSize;

  _SnakePainter({required this.state, required this.cellSize});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.grey.shade900;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final gridPaint = Paint()
      ..color = Colors.grey.shade800
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    for (var i = 0; i <= state.gridWidth; i++) {
      canvas.drawLine(
        Offset(i * cellSize, 0),
        Offset(i * cellSize, size.height),
        gridPaint,
      );
    }
    for (var i = 0; i <= state.gridHeight; i++) {
      canvas.drawLine(
        Offset(0, i * cellSize),
        Offset(size.width, i * cellSize),
        gridPaint,
      );
    }

    if (state.snake.isNotEmpty) {
      final headPaint = Paint()..color = Colors.green.shade700;
      final bodyPaint = Paint()..color = Colors.green;
      for (var i = 0; i < state.snake.length; i++) {
        final segment = state.snake[i];
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            segment.x * cellSize + 1,
            segment.y * cellSize + 1,
            cellSize - 2,
            cellSize - 2,
          ),
          const Radius.circular(4),
        );
        canvas.drawRRect(rect, i == 0 ? headPaint : bodyPaint);
      }
    }

    final foodPaint = Paint()..color = Colors.red;
    final foodRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        state.food.x * cellSize + 2,
        state.food.y * cellSize + 2,
        cellSize - 4,
        cellSize - 4,
      ),
      Radius.circular(cellSize / 2),
    );
    canvas.drawRRect(foodRect, foodPaint);
  }

  @override
  bool shouldRepaint(covariant _SnakePainter oldDelegate) => true;
}
