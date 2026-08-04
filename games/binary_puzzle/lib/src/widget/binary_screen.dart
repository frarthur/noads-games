import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../binary_game.dart';
import '../binary_state.dart';

class BinaryScreen extends StatefulWidget {
  final BinaryGame game;

  const BinaryScreen({super.key, required this.game});

  @override
  State<BinaryScreen> createState() => _BinaryScreenState();
}

class _BinaryScreenState extends State<BinaryScreen> {
  StreamSubscription<GameState>? _subscription;
  late BinaryState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = BinaryState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(6, (_) => List.filled(6, null)),
      solution: List.generate(6, (_) => List.filled(6, 0)),
      userGrid: List.generate(6, (_) => List.filled(6, null)),
      givenCells: List.generate(6, (_) => List.filled(6, false)),
      size: 6,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as BinaryState;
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
      title: 'Binary Puzzle',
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
                                  _currentState.selectedRow == row ||
                                  _currentState.selectedCol == col;
                              final isSameCell =
                                  _currentState.selectedRow == row &&
                                  _currentState.selectedCol == col;

                              final content = value != null
                                  ? Text(
                                      '$value',
                                      style: TextStyle(
                                        fontSize: cellSize * 0.45,
                                        fontWeight: isGiven
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: isGiven
                                            ? scheme.onSurface
                                            : scheme.primary,
                                      ),
                                    )
                                  : const SizedBox.shrink();

                              return GestureDetector(
                                onTap: () => widget.game.cellTap(row, col),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey.shade400,
                                      width: 0.5,
                                    ),
                                    color: isSameCell
                                        ? scheme.primaryContainer
                                        : isSelected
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
