import 'dart:async';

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
  DateTime _lastMove = DateTime.now();
  DateTime _lastDrop = DateTime.now();
  int _moveIntervalMs = 80;

  @override
  void initState() {
    super.initState();
    _currentState = TetrisState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: List.generate(
        TetrisGame.rows,
        (_) => List.filled(TetrisGame.cols, null),
      ),
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as TetrisState;
          _showPause = false;
        });
      }
    });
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
          LayoutBuilder(
              builder: (context, constraints) {
                final cellSize = (constraints.maxWidth / (TetrisGame.cols + 2)).clamp(
                  0.0,
                  28.0,
                );
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_currentState.superMode) _buildHeldPiece(cellSize),
                    CustomPaint(
                      size: Size(
                        cellSize * TetrisGame.cols,
                        cellSize * TetrisGame.rows,
                      ),
                      painter: _TetrisPainter(
                        state: _currentState,
                        cellSize: cellSize,
                      ),
                    ),
                  ],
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
              onRestart: () => widget.game.start(),
              onQuit: () {
                widget.game.dispose();
                Navigator.of(context).pop();
              },
            ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => widget.game.rotate(),
              onHorizontalDragUpdate: (d) {
                final now = DateTime.now();
                if (now.difference(_lastMove).inMilliseconds < _moveIntervalMs) return;
                final dx = d.delta.dx;
                if (dx.abs() < 3) return;
                _lastMove = now;
                if (dx > 0) { widget.game.moveRight(); } else { widget.game.moveLeft(); }
              },
              onVerticalDragUpdate: (d) {
                if (d.delta.dy <= 0) return;
                final now = DateTime.now();
                if (now.difference(_lastDrop).inMilliseconds < 50) return;
                _lastDrop = now;
                widget.game.moveDown();
              },
              onVerticalDragEnd: (d) {
                final v = d.primaryVelocity ?? 0;
                if (_currentState.superMode && v < -200) { widget.game.holdPiece(); }
              },
            ),
          ),
          Positioned(
            top: 0, right: 0,
            child: SafeArea(
              child: IconButton(
                icon: Icon(Icons.tune, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                onPressed: _showSensitivityDialog,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSensitivityDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          IconButton(icon: const Icon(Icons.close), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () => Navigator.of(ctx).pop()),
          const SizedBox(width: 8),
          const Text('Sensibilité'),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Vitesse de déplacement : ${_moveIntervalMs}ms', style: const TextStyle(fontSize: 12)),
          Slider(value: _moveIntervalMs.toDouble(), min: 20, max: 200, divisions: 18, label: '${_moveIntervalMs}ms', onChanged: (v) => setState(() => _moveIntervalMs = v.round())),
        ]),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Fermer'))],
      ),
    );
  }

  Widget _buildHeldPiece(double cellSize) {
    final piece = _currentState.heldPiece;
    final color = _currentState.heldPieceColor;
    final s = cellSize * 0.5;
    return Container(
      width: s * 4 + 8,
      height: s * 2 + 32,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(4),
        color: _currentState.canHold
            ? Theme.of(context).colorScheme.surfaceContainerHighest
            : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('Hold', style: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        if (piece != null && color != null)
          SizedBox(
            width: s * piece[0].length,
            height: s * piece.length,
            child: CustomPaint(painter: _PiecePainter(piece: piece, color: color, cellSize: s)),
          ),
      ]),
    );
  }
}

class _PiecePainter extends CustomPainter {
  final List<List<int>> piece;
  final Color color;
  final double cellSize;
  _PiecePainter({required this.piece, required this.color, required this.cellSize});
  @override
  void paint(Canvas canvas, Size size) {
    for (var y = 0; y < piece.length; y++) {
      for (var x = 0; x < piece[y].length; x++) {
        if (piece[y][x] != 0) {
          final p = Paint()..color = color;
          canvas.drawRect(Rect.fromLTWH(x * cellSize, y * cellSize, cellSize, cellSize), p);
        }
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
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
          final isClearing = state.clearingRows?.contains(y) ?? false;
          final paint = Paint()..color = isClearing ? Colors.white : color;
          canvas.drawRect(
            Rect.fromLTWH(
              x * cellSize + 1,
              y * cellSize + 1,
              cellSize - 2,
              cellSize - 2,
            ),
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
