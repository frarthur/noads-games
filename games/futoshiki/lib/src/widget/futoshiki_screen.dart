import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../futoshiki_game.dart';
import '../futoshiki_state.dart';

class FutoshikiScreen extends StatefulWidget {
  final FutoshikiGame game;

  const FutoshikiScreen({super.key, required this.game});

  @override
  State<FutoshikiScreen> createState() => _FutoshikiScreenState();
}

class _FutoshikiScreenState extends State<FutoshikiScreen> {
  StreamSubscription<GameState>? _subscription;
  late FutoshikiState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = FutoshikiState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      solution: [],
      puzzle: [],
      givenCells: [],
      horizontalInequalities: [],
      verticalInequalities: [],
      userGrid: [],
      size: 4,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as FutoshikiState;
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
      title: 'Futoshiki',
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
                      final totalSize =
                          constraints.maxWidth < constraints.maxHeight
                          ? constraints.maxWidth
                          : constraints.maxHeight;
                      final cellSize = (totalSize - (size - 1) * 4) / size;
                      return SizedBox(
                        width: totalSize,
                        height: totalSize,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(size * 2 - 1, (rowIdx) {
                            final isCellRow = rowIdx % 2 == 0;
                            final gridRow = rowIdx ~/ 2;

                            if (isCellRow) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(size * 2 - 1, (colIdx) {
                                  final isCell = colIdx % 2 == 0;
                                  final gridCol = colIdx ~/ 2;

                                  if (isCell) {
                                    final value = _currentState
                                        .userGrid[gridRow][gridCol];
                                    final isGiven = _currentState
                                        .givenCells[gridRow][gridCol];
                                    final isSelected =
                                        _currentState.selectedRow == gridRow &&
                                        _currentState.selectedCol == gridCol;

                                    return GestureDetector(
                                      onTap: () => widget.game.selectCell(
                                        gridRow,
                                        gridCol,
                                      ),
                                      child: Container(
                                        width: cellSize,
                                        height: cellSize,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: scheme.outlineVariant,
                                            width: 0.5,
                                          ),
                                          color: isSelected
                                              ? scheme.primaryContainer
                                              : null,
                                        ),
                                        child: Center(
                                          child: value != null
                                              ? Text(
                                                  '$value',
                                                  style: TextStyle(
                                                    fontSize: cellSize * 0.4,
                                                    fontWeight: isGiven
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                    color: isGiven
                                                        ? scheme.onSurface
                                                        : scheme.primary,
                                                  ),
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                      ),
                                    );
                                  } else {
                                    final inequalityCol = gridCol;
                                    final inequality = _currentState
                                        .horizontalInequalities[gridRow][inequalityCol];
                                    return SizedBox(
                                      width: 4,
                                      height: cellSize,
                                      child: Center(
                                        child: inequality != null
                                            ? Text(
                                                inequality,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    );
                                  }
                                }),
                              );
                            } else {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(size * 2 - 1, (colIdx) {
                                  final isCell = colIdx % 2 == 0;
                                  final gridCol = colIdx ~/ 2;

                                  if (isCell) {
                                    final inequality = _currentState
                                        .verticalInequalities[gridRow][gridCol];
                                    return SizedBox(
                                      width: cellSize,
                                      height: 4,
                                      child: Center(
                                        child: inequality != null
                                            ? Text(
                                                inequality,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    );
                                  } else {
                                    return SizedBox(width: 4, height: 4);
                                  }
                                }),
                              );
                            }
                          }),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: _NumberPad(
                  size: size,
                  onNumber: (num) {
                    if (_currentState.selectedRow != null &&
                        _currentState.selectedCol != null) {
                      final row = _currentState.selectedRow!;
                      final col = _currentState.selectedCol!;
                      if (num == 0) {
                        widget.game.eraseCell(row, col);
                      } else {
                        widget.game.placeNumber(row, col, num);
                      }
                    }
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

class _NumberPad extends StatelessWidget {
  final int size;
  final void Function(int num) onNumber;

  const _NumberPad({required this.size, required this.onNumber});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: [
        ...List.generate(size, (i) {
          final num = i + 1;
          return ElevatedButton(
            onPressed: () => onNumber(num),
            child: Text('$num'),
          );
        }),
        ElevatedButton(
          onPressed: () => onNumber(0),
          child: const Text('Effacer'),
        ),
      ],
    );
  }
}
