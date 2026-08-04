import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../sudoku_game.dart';
import '../sudoku_state.dart';

class SudokuScreen extends StatefulWidget {
  final SudokuGame game;

  const SudokuScreen({super.key, required this.game});

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends State<SudokuScreen> {
  StreamSubscription<GameState>? _subscription;
  late SudokuState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = SudokuState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(9, (_) => List.filled(9, 0)),
      solution: List.generate(9, (_) => List.filled(9, 0)),
      userGrid: List.generate(9, (_) => List.filled(9, null)),
      givenCells: List.generate(9, (_) => List.filled(9, false)),
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as SudokuState;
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
      title: 'Sudoku',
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
                  'Score: ${_currentState.score} | Erreurs: ${_currentState.errors}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 9,
                          ),
                      itemCount: 81,
                      itemBuilder: (context, index) {
                        final row = index ~/ 9;
                        final col = index % 9;
                        final value = _currentState.userGrid[row][col];
                        final isGiven = _currentState.givenCells[row][col];
                        final notes = _currentState.notes[row][col];
                        final isSelected =
                            _currentState.selectedRow == row &&
                            _currentState.selectedCol == col;
                        final isSameRegion =
                            _currentState.selectedRow != null &&
                            _currentState.selectedCol != null &&
                            row ~/ 3 == _currentState.selectedRow! ~/ 3 &&
                            col ~/ 3 == _currentState.selectedCol! ~/ 3;

                        final Widget content;
                        final scheme = Theme.of(context).colorScheme;
                        if (value != null) {
                          content = Text(
                            '$value',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: isGiven
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isGiven
                                  ? scheme.onSurface
                                  : scheme.primary,
                            ),
                          );
                        } else if (notes.isNotEmpty) {
                          content = Padding(
                            padding: const EdgeInsets.all(1),
                            child: _NotesGrid(notes: notes),
                          );
                        } else {
                          content = const SizedBox.shrink();
                        }

                        return GestureDetector(
                          onTap: () => widget.game.selectCell(row, col),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.grey.shade400,
                                width: 0.5,
                              ),
                              color: isSelected
                                  ? scheme.primaryContainer
                                  : isSameRegion
                                  ? scheme.primaryContainer.withValues(
                                      alpha: 0.4,
                                    )
                                  : null,
                            ),
                            child: Center(child: content),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(4),
                child: IconButton.filledTonal(
                  tooltip: 'Mode notes',
                  onPressed: widget.game.togglePencilMode,
                  icon: const Icon(Icons.edit),
                  style: _currentState.pencilMode
                      ? IconButton.styleFrom(
                          backgroundColor: Colors.blue.shade200,
                        )
                      : null,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  spacing: 4,
                  children: List.generate(10, (i) {
                    final num = i == 9 ? 0 : i + 1;
                    return ElevatedButton(
                      onPressed: () {
                        if (_currentState.selectedRow != null &&
                            _currentState.selectedCol != null) {
                          final row = _currentState.selectedRow!;
                          final col = _currentState.selectedCol!;
                          if (num == 0) {
                            widget.game.eraseCell(row, col);
                          } else if (_currentState.pencilMode) {
                            widget.game.toggleNote(row, col, num);
                          } else {
                            widget.game.placeNumber(row, col, num);
                          }
                        }
                      },
                      child: Text(num == 0 ? 'Effacer' : '$num'),
                    );
                  }),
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

class _NotesGrid extends StatelessWidget {
  final Set<int> notes;

  const _NotesGrid({required this.notes});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(3, (r) {
        return Expanded(
          child: Row(
            children: List.generate(3, (c) {
              final num = r * 3 + c + 1;
              return Expanded(
                child: Center(
                  child: Text(
                    notes.contains(num) ? '$num' : '',
                    style: TextStyle(
                      fontSize: 7,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
}
