import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../nonogram_game.dart';
import '../nonogram_state.dart';

class NonogramScreen extends StatefulWidget {
  final NonogramGame game;

  const NonogramScreen({super.key, required this.game});

  @override
  State<NonogramScreen> createState() => _NonogramScreenState();
}

class _NonogramScreenState extends State<NonogramScreen> {
  StreamSubscription<GameState>? _subscription;
  late NonogramState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = NonogramState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      solution: List.generate(5, (_) => List.filled(5, 0)),
      userGrid: List.generate(5, (_) => List.filled(5, 0)),
      rowClues: List.generate(5, (_) => <int>[]),
      colClues: List.generate(5, (_) => <int>[]),
      givenCells: List.generate(5, (_) => List.filled(5, false)),
      size: 5,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as NonogramState;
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
    final maxRowClues = _currentState.rowClues
        .map((c) => c.length)
        .fold(0, (a, b) => a > b ? a : b);
    final maxColClues = _currentState.colClues
        .map((c) => c.length)
        .fold(0, (a, b) => a > b ? a : b);

    return GameScreenWrapper(
      title: 'Nonogram',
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
                      final clueWidth = 32.0 * maxRowClues;
                      final clueHeight = 32.0 * maxColClues;
                      final availableWidth = (constraints.maxWidth - clueWidth).clamp(0, constraints.maxWidth);
                      final availableHeight = (constraints.maxHeight - clueHeight).clamp(0, constraints.maxHeight);
                      final cellSize = (availableWidth / size < availableHeight / size
                          ? availableWidth / size
                          : availableHeight / size)
                          .clamp(16.0, 100.0);
                      final gridSize = cellSize * size;
                      final widgetSize = Size(
                        (gridSize + clueWidth).clamp(0, constraints.maxWidth),
                        (gridSize + clueHeight).clamp(0, constraints.maxHeight),
                      );

                      return Center(
                        child: SizedBox(
                          width: widgetSize.width,
                          height: widgetSize.height,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: gridSize + clueWidth,
                              height: gridSize + clueHeight,
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: clueHeight,
                                child: Row(
                                  children: [
                                    SizedBox(width: clueWidth),
                                    Expanded(
                                      child: Row(
                                        children: List.generate(size, (c) {
                                          return SizedBox(
                                            width: cellSize,
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: List.generate(
                                                maxColClues,
                                                (i) {
                                                  final clues =
                                                      _currentState.colClues[c];
                                                  final index =
                                                      i -
                                                      (maxColClues -
                                                          clues.length);
                                                  final display = index >= 0
                                                      ? clues[index]
                                                      : null;
                                                  return SizedBox(
                                                    height: 20,
                                                    child: Center(
                                                      child: Text(
                                                        display?.toString() ??
                                                            '',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              scheme.onSurface,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: clueWidth,
                                      child: Column(
                                        children: List.generate(size, (r) {
                                          final clues =
                                              _currentState.rowClues[r];
                                          return SizedBox(
                                            height: cellSize,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: List.generate(
                                                maxRowClues,
                                                (i) {
                                                  final index =
                                                      i -
                                                      (maxRowClues -
                                                          clues.length);
                                                  final display = index >= 0
                                                      ? clues[index]
                                                      : null;
                                                  return SizedBox(
                                                    width: 24,
                                                    child: Center(
                                                      child: Text(
                                                        display?.toString() ??
                                                            '',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              scheme.onSurface,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                    SizedBox(
                                      width: gridSize,
                                      height: gridSize,
                                      child: GridView.builder(
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: size,
                                            ),
                                        itemCount: size * size,
                                        itemBuilder: (context, index) {
                                          final row = index ~/ size;
                                          final col = index % size;
                                          final value =
                                              _currentState.userGrid[row][col];

                                          Color? bgColor;
                                          Widget content =
                                              const SizedBox.shrink();

                                          if (value == 1) {
                                            bgColor = scheme.primary;
                                          } else if (value == -1) {
                                            content = Icon(
                                              Icons.close,
                                              size: cellSize * 0.5,
                                              color: scheme.onSurfaceVariant,
                                            );
                                          }

                                          return GestureDetector(
                                            onTap: () =>
                                                widget.game.cellTap(row, col),
                                            onLongPress: () =>
                                                widget.game.cellCross(row, col),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: Colors.grey.shade400,
                                                  width: 0.5,
                                                ),
                                                color: bgColor,
                                              ),
                                              child: Center(child: content),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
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
