import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../hashi_game.dart';
import '../hashi_state.dart';

class HashiScreen extends StatefulWidget {
  final HashiGame game;

  const HashiScreen({super.key, required this.game});

  @override
  State<HashiScreen> createState() => _HashiScreenState();
}

class _HashiScreenState extends State<HashiScreen> {
  StreamSubscription<GameState>? _subscription;
  late HashiState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = HashiState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      values: List.generate(6, (_) => List.filled(6, 0)),
      horizontalBridges: List.generate(6, (_) => List.filled(6, 0)),
      verticalBridges: List.generate(6, (_) => List.filled(6, 0)),
      rows: 6,
      cols: 6,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as HashiState;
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
    final scheme = Theme.of(context).colorScheme;
    final rows = _currentState.rows;
    final cols = _currentState.cols;

    return GameScreenWrapper(
      title: 'Hashi',
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Score: ${_currentState.score}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final maxH = constraints.maxHeight;
                    final cellW = maxW / cols;
                    final cellH = maxH / rows;
                    final cellSize = min(cellW, cellH);
                    final totalW = cellSize * cols;
                    final totalH = cellSize * rows;

                    return Center(
                      child: GestureDetector(
                        onTapDown: (details) {
                          final r = details.localPosition.dy ~/ cellSize;
                          final c = details.localPosition.dx ~/ cellSize;
                          if (r >= 0 && r < rows && c >= 0 && c < cols) {
                            widget.game.onTap(r, c);
                          }
                        },
                        child: SizedBox(
                          width: totalW,
                          height: totalH,
                          child: CustomPaint(
                            painter: _HashiPainter(
                              state: _currentState,
                              cellSize: cellSize,
                              scheme: scheme,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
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
          if (_currentState.status == GameStatus.won)
            GameOverOverlay(
              won: true,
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
        ],
      ),
    );
  }
}

class _HashiPainter extends CustomPainter {
  final HashiState state;
  final double cellSize;
  final ColorScheme scheme;

  _HashiPainter({
    required this.state,
    required this.cellSize,
    required this.scheme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = scheme.surface;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    _drawGridLines(canvas);
    _drawBridges(canvas);
    _drawIslands(canvas);
  }

  void _drawGridLines(Canvas canvas) {
    final linePaint = Paint()
      ..color = scheme.outlineVariant.withAlpha(60)
      ..strokeWidth = 0.5;

    for (var r = 0; r <= state.rows; r++) {
      canvas.drawLine(
        Offset(0, r * cellSize),
        Offset(state.cols * cellSize, r * cellSize),
        linePaint,
      );
    }
    for (var c = 0; c <= state.cols; c++) {
      canvas.drawLine(
        Offset(c * cellSize, 0),
        Offset(c * cellSize, state.rows * cellSize),
        linePaint,
      );
    }
  }

  void _drawBridges(Canvas canvas) {
    final bridgePaint = Paint()
      ..color = scheme.primary
      ..strokeWidth = cellSize * 0.1
      ..strokeCap = StrokeCap.round;

    final bridgePaint2 = Paint()
      ..color = scheme.primary
      ..strokeWidth = cellSize * 0.05
      ..strokeCap = StrokeCap.round;

    for (var r = 0; r < state.rows; r++) {
      for (var c = 0; c < state.cols; c++) {
        final cx = c * cellSize + cellSize / 2;
        final cy = r * cellSize + cellSize / 2;

        if (state.horizontalBridges[r][c] > 0) {
          final ncx = (c + 1) * cellSize + cellSize / 2;
          final ncy = cy;
          final offset = cellSize * 0.05;
          if (state.horizontalBridges[r][c] >= 1) {
            canvas.drawLine(
              Offset(cx, cy - offset),
              Offset(ncx, ncy - offset),
              state.horizontalBridges[r][c] >= 2 ? bridgePaint2 : bridgePaint,
            );
          }
          if (state.horizontalBridges[r][c] >= 2) {
            canvas.drawLine(
              Offset(cx, cy + offset),
              Offset(ncx, ncy + offset),
              bridgePaint2,
            );
          }
        }

        if (state.verticalBridges[r][c] > 0) {
          final ncx = cx;
          final ncy = (r + 1) * cellSize + cellSize / 2;
          final offset = cellSize * 0.05;
          if (state.verticalBridges[r][c] >= 1) {
            canvas.drawLine(
              Offset(cx - offset, cy),
              Offset(ncx - offset, ncy),
              state.verticalBridges[r][c] >= 2 ? bridgePaint2 : bridgePaint,
            );
          }
          if (state.verticalBridges[r][c] >= 2) {
            canvas.drawLine(
              Offset(cx + offset, cy),
              Offset(ncx + offset, ncy),
              bridgePaint2,
            );
          }
        }
      }
    }
  }

  void _drawIslands(Canvas canvas) {
    for (var r = 0; r < state.rows; r++) {
      for (var c = 0; c < state.cols; c++) {
        if (state.values[r][c] > 0) {
          _drawIsland(canvas, r, c);
        }
      }
    }
  }

  void _drawIsland(Canvas canvas, int r, int c) {
    final cx = c * cellSize + cellSize / 2;
    final cy = r * cellSize + cellSize / 2;
    final radius = cellSize * 0.35;
    final isSelected = state.selectedRow == r && state.selectedCol == c;

    final circlePaint = Paint()
      ..color = isSelected ? scheme.primary : scheme.primaryContainer;
    canvas.drawCircle(Offset(cx, cy), radius, circlePaint);

    final borderPaint = Paint()
      ..color = isSelected ? scheme.primary : scheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 3.0 : 2.0;
    canvas.drawCircle(Offset(cx, cy), radius, borderPaint);

    final value = state.values[r][c];
    final tp = TextPainter(
      text: TextSpan(
        text: '$value',
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontSize: cellSize * 0.35,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));

    var bridgeCount = 0;
    if (c > 0) bridgeCount += state.horizontalBridges[r][c - 1];
    if (c < state.cols - 1) bridgeCount += state.horizontalBridges[r][c];
    if (r > 0) bridgeCount += state.verticalBridges[r - 1][c];
    if (r < state.rows - 1) bridgeCount += state.verticalBridges[r][c];

    final countTp = TextPainter(
      text: TextSpan(
        text: '$bridgeCount/${state.values[r][c]}',
        style: TextStyle(
          color: scheme.onSurface,
          fontSize: cellSize * 0.15,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    countTp.layout();
    countTp.paint(
      canvas,
      Offset(cx - countTp.width / 2, cy + radius + 2),
    );
  }

  @override
  bool shouldRepaint(covariant _HashiPainter oldDelegate) {
    return true;
  }
}
