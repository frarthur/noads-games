import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../fillomino_game.dart';
import '../fillomino_state.dart';

class FillominoScreen extends StatefulWidget {
  final FillominoGame game;

  const FillominoScreen({super.key, required this.game});

  @override
  State<FillominoScreen> createState() => _FillominoScreenState();
}

class _FillominoScreenState extends State<FillominoScreen> {
  StreamSubscription<GameState>? _subscription;
  late FillominoState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = FillominoState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(5, (_) => List.filled(5, null)),
      solution: List.generate(5, (_) => List.filled(5, 0)),
      userGrid: List.generate(5, (_) => List.filled(5, null)),
      givenCells: List.generate(5, (_) => List.filled(5, false)),
      size: 5,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as FillominoState;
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
    final regionColors = <int, Color>{};

    return GameScreenWrapper(
      title: 'Fillomino',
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
                              final value = _currentState.userGrid[row][col];
                              final isGiven =
                                  _currentState.givenCells[row][col];
                              final isSelected =
                                  _currentState.selectedRow == row &&
                                  _currentState.selectedCol == col;
                              Color? bgColor;
                              if (value != null) {
                                regionColors.putIfAbsent(value, () {
                                  final h = (value * 47 % 360).toDouble();
                                  return HSLColor.fromAHSL(
                                    0.3,
                                    h,
                                    0.5,
                                    0.5,
                                  ).toColor();
                                });
                                bgColor = regionColors[value];
                              }

                              return GestureDetector(
                                onTap: () => widget.game.cellTap(row, col),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: isGiven
                                            ? scheme.primary
                                            : scheme.outlineVariant,
                                        width: isGiven ? 2 : 0.5,
                                      ),
                                      left: BorderSide(
                                        color: isGiven
                                            ? scheme.primary
                                            : scheme.outlineVariant,
                                        width: isGiven ? 2 : 0.5,
                                      ),
                                      right: BorderSide(
                                        color: isGiven
                                            ? scheme.primary
                                            : scheme.outlineVariant,
                                        width: isGiven ? 2 : 0.5,
                                      ),
                                      bottom: BorderSide(
                                        color: isGiven
                                            ? scheme.primary
                                            : scheme.outlineVariant,
                                        width: isGiven ? 2 : 0.5,
                                      ),
                                    ),
                                    color: isSelected
                                        ? scheme.primaryContainer
                                        : bgColor,
                                  ),
                                  child: Center(
                                    child: value != null
                                        ? Text(
                                            '$value',
                                            style: TextStyle(
                                              fontSize: cellSize * 0.32,
                                              fontWeight: isGiven
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              color: scheme.onSurface,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var n = 1; n <= size; n++)
                      ActionChip(
                        label: Text('$n'),
                        onPressed: () => widget.game.setNumber(n),
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ActionChip(
                      label: const Icon(Icons.delete, size: 20),
                      onPressed: () => widget.game.clearSelected(),
                      backgroundColor: scheme.errorContainer,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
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
