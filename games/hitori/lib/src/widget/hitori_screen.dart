import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../hitori_game.dart';
import '../hitori_state.dart';

class HitoriScreen extends StatefulWidget {
  final HitoriGame game;

  const HitoriScreen({super.key, required this.game});

  @override
  State<HitoriScreen> createState() => _HitoriScreenState();
}

class _HitoriScreenState extends State<HitoriScreen> {
  StreamSubscription<GameState>? _subscription;
  late HitoriState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = HitoriState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(5, (_) => List.filled(5, 0)),
      shaded: List.generate(5, (_) => List.filled(5, false)),
      size: 5,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as HitoriState;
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
      title: 'Hitori',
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
                      final cellSize = constraints.maxWidth / size;
                      final totalSize = cellSize * size;

                      return Center(
                        child: SizedBox(
                          width: totalSize,
                          height: totalSize,
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: size,
                                ),
                            itemCount: size * size,
                            itemBuilder: (context, index) {
                              final row = index ~/ size;
                              final col = index % size;
                              final value = _currentState.puzzle[row][col];
                              final isShaded = _currentState.shaded[row][col];

                              return GestureDetector(
                                onTap: () => widget.game.tapCell(row, col),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: scheme.outlineVariant,
                                      width: 0.5,
                                    ),
                                    color: isShaded
                                        ? scheme.onSurface
                                        : scheme.surface,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$value',
                                      style: TextStyle(
                                        fontSize: cellSize * 0.45,
                                        fontWeight: FontWeight.bold,
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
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
}
