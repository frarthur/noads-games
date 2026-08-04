import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../hidato_game.dart';
import '../hidato_state.dart';

class HidatoScreen extends StatefulWidget {
  final HidatoGame game;

  const HidatoScreen({super.key, required this.game});

  @override
  State<HidatoScreen> createState() => _HidatoScreenState();
}

class _HidatoScreenState extends State<HidatoScreen> {
  StreamSubscription<GameState>? _subscription;
  late HidatoState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = HidatoState(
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
          _currentState = s as HidatoState;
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
    final maxNumber = size * size;

    return GameScreenWrapper(
      title: 'Hidato',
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

                              return GestureDetector(
                                onTap: () => widget.game.selectCell(row, col),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected
                                          ? scheme.primary
                                          : scheme.outlineVariant,
                                      width: isSelected ? 2 : 0.5,
                                    ),
                                    color: isSelected
                                        ? scheme.primaryContainer
                                        : isGiven
                                        ? scheme.primaryContainer.withAlpha(60)
                                        : null,
                                  ),
                                  child: Center(
                                    child: value != null
                                        ? Text(
                                            '$value',
                                            style: TextStyle(
                                              fontSize: cellSize * 0.35,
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
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (var n = 1; n <= maxNumber; n++)
                      SizedBox(
                        width: 40,
                        height: 36,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: scheme.surfaceContainerHighest,
                            foregroundColor: scheme.onSurface,
                            textStyle: const TextStyle(fontSize: 13),
                          ),
                          onPressed: () => widget.game.placeNumber(n),
                          child: Text('$n'),
                        ),
                      ),
                    SizedBox(
                      width: 40,
                      height: 36,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: scheme.errorContainer,
                          foregroundColor: scheme.onErrorContainer,
                        ),
                        onPressed: () => widget.game.clearSelected(),
                        child: const Icon(Icons.delete, size: 18),
                      ),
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
