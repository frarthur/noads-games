import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../skyscrapers_game.dart';
import '../skyscrapers_state.dart';

class SkyscrapersScreen extends StatefulWidget {
  final SkyscrapersGame game;

  const SkyscrapersScreen({super.key, required this.game});

  @override
  State<SkyscrapersScreen> createState() => _SkyscrapersScreenState();
}

class _SkyscrapersScreenState extends State<SkyscrapersScreen> {
  StreamSubscription<GameState>? _subscription;
  late SkyscrapersState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = SkyscrapersState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      solution: [],
      puzzle: [],
      givenCells: [],
      topClues: [],
      bottomClues: [],
      leftClues: [],
      rightClues: [],
      userGrid: [],
      size: 4,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as SkyscrapersState;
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
      title: 'Skyscrapers',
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
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: _buildGridWithClues(context),
                    ),
                  ),
                ),
              ),
              _buildNumberPad(context),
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

  Widget _buildGridWithClues(BuildContext context) {
    final size = _currentState.size;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scheme = Theme.of(context).colorScheme;
        final totalSize = (constraints.maxWidth).clamp(0.0, constraints.maxWidth);
        final clueSize = (totalSize / (size + 2)).clamp(0.0, totalSize).toDouble();
        final gridCellSize = (totalSize / (size + 1.6)).clamp(0.0, totalSize).toDouble();

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: clueSize, height: clueSize),
                ...List.generate(size, (col) {
                  return SizedBox(
                    width: gridCellSize,
                    height: clueSize,
                    child: Center(
                      child: Text(
                        '${_currentState.topClues[col]}',
                        style: TextStyle(
                          fontSize: _clueFontSize(size),
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  );
                }),
                SizedBox(width: clueSize, height: clueSize),
              ],
            ),
            ...List.generate(size, (row) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: clueSize,
                    height: gridCellSize,
                    child: Center(
                      child: Text(
                        '${_currentState.leftClues[row]}',
                        style: TextStyle(
                          fontSize: _clueFontSize(size),
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ),
                  ...List.generate(size, (col) {
                    return _buildCell(context, row, col, gridCellSize);
                  }),
                  SizedBox(
                    width: clueSize,
                    height: gridCellSize,
                    child: Center(
                      child: Text(
                        '${_currentState.rightClues[row]}',
                        style: TextStyle(
                          fontSize: _clueFontSize(size),
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: clueSize, height: clueSize),
                ...List.generate(size, (col) {
                  return SizedBox(
                    width: gridCellSize,
                    height: clueSize,
                    child: Center(
                      child: Text(
                        '${_currentState.bottomClues[col]}',
                        style: TextStyle(
                          fontSize: _clueFontSize(size),
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  );
                }),
                SizedBox(width: clueSize, height: clueSize),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCell(BuildContext context, int row, int col, double cellSize) {
    final scheme = Theme.of(context).colorScheme;
    final value = _currentState.userGrid[row][col];
    final isGiven = _currentState.givenCells[row][col];
    final isSelected =
        _currentState.selectedRow == row && _currentState.selectedCol == col;

    return GestureDetector(
      onTap: () => widget.game.selectCell(row, col),
      child: Container(
        width: cellSize,
        height: cellSize,
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outlineVariant, width: 0.5),
          color: isSelected
              ? scheme.primaryContainer
              : isGiven
              ? scheme.surfaceContainerHighest
              : null,
        ),
        child: Center(
          child: value != null
              ? Text(
                  '$value',
                  style: TextStyle(
                    fontSize: _digitFontSize(_currentState.size),
                    fontWeight: isGiven ? FontWeight.bold : FontWeight.normal,
                    color: isGiven ? scheme.onSurface : scheme.primary,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildNumberPad(BuildContext context) {
    final size = _currentState.size;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: [
          ...List.generate(size, (i) {
            final num = i + 1;
            return ElevatedButton(
              onPressed: () => _placeOrErase(num),
              child: Text('$num', style: const TextStyle(fontSize: 18)),
            );
          }),
          ElevatedButton(
            onPressed: () => _placeOrErase(0),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.errorContainer,
            ),
            child: const Icon(Icons.undo),
          ),
        ],
      ),
    );
  }

  void _placeOrErase(int value) {
    if (_currentState.selectedRow == null ||
        _currentState.selectedCol == null) {
      return;
    }
    final row = _currentState.selectedRow!;
    final col = _currentState.selectedCol!;
    if (value == 0) {
      widget.game.eraseCell(row, col);
    } else {
      widget.game.placeNumber(row, col, value);
    }
  }

  double _clueFontSize(int size) {
    return switch (size) {
      4 => 16.0,
      5 => 14.0,
      6 => 13.0,
      7 => 12.0,
      _ => 14.0,
    };
  }

  double _digitFontSize(int size) {
    return switch (size) {
      4 => 22.0,
      5 => 20.0,
      6 => 17.0,
      7 => 15.0,
      _ => 18.0,
    };
  }
}
