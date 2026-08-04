import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../slitherlink_game.dart';
import '../slitherlink_state.dart';

class SlitherlinkScreen extends StatefulWidget {
  final SlitherlinkGame game;

  const SlitherlinkScreen({super.key, required this.game});

  @override
  State<SlitherlinkScreen> createState() => _SlitherlinkScreenState();
}

class _SlitherlinkScreenState extends State<SlitherlinkScreen> {
  StreamSubscription<GameState>? _subscription;
  late SlitherlinkState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = SlitherlinkState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      horizontalEdges: List.generate(6, (_) => List.filled(5, false)),
      verticalEdges: List.generate(5, (_) => List.filled(6, false)),
      clues: List.generate(5, (_) => List.filled(5, -1)),
      size: 5,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as SlitherlinkState;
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
    final size = _currentState.size;
    final scheme = Theme.of(context).colorScheme;

    return GameScreenWrapper(
      title: 'Slitherlink',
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
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cellSize = constraints.maxWidth / (size + 1.5);
                      final totalSize = cellSize * (size + 0.5);
                      final dotCount = size + 1;

                      return Center(
                        child: SizedBox(
                          width: totalSize,
                          height: totalSize,
                          child: Stack(
                            children: _buildGrid(cellSize, dotCount, scheme),
                          ),
                        ),
                      );
                    },
                  ),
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

  List<Widget> _buildGrid(double cellSize, int dotCount, ColorScheme scheme) {
    final widgets = <Widget>[];
    final size = _currentState.size;

    for (var r = 0; r < dotCount; r++) {
      for (var c = 0; c < dotCount; c++) {
        widgets.add(
          Positioned(
            left: c * cellSize - 4,
            top: r * cellSize - 4,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: scheme.onSurface,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      }
    }

    for (var r = 0; r <= size; r++) {
      for (var c = 0; c < size; c++) {
        final isActive = _currentState.horizontalEdges[r][c];
        widgets.add(
          Positioned(
            left: c * cellSize,
            top: r * cellSize - 4,
            child: GestureDetector(
              onTap: () => widget.game.tapHorizontalEdge(r, c),
              child: Container(
                width: cellSize,
                height: 12,
                decoration: BoxDecoration(
                  color: isActive ? scheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        );
      }
    }

    for (var r = 0; r < size; r++) {
      for (var c = 0; c <= size; c++) {
        final isActive = _currentState.verticalEdges[r][c];
        widgets.add(
          Positioned(
            left: c * cellSize - 4,
            top: r * cellSize,
            child: GestureDetector(
              onTap: () => widget.game.tapVerticalEdge(r, c),
              child: Container(
                width: 12,
                height: cellSize,
                decoration: BoxDecoration(
                  color: isActive ? scheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        );
      }
    }

    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        final clue = _currentState.clues[r][c];
        if (clue >= 0) {
          widgets.add(
            Positioned(
              left: c * cellSize + cellSize * 0.12,
              top: r * cellSize + cellSize * 0.12,
              child: Container(
                width: cellSize * 0.76,
                height: cellSize * 0.76,
                alignment: Alignment.center,
                child: Text(
                  '$clue',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: cellSize * 0.45,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }
      }
    }

    return widgets;
  }
}
