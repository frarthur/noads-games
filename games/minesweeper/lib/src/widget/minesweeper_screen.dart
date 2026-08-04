import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../minesweeper_game.dart';
import '../minesweeper_state.dart';
import '../minesweeper_generator.dart';

class MinesweeperScreen extends StatefulWidget {
  final MinesweeperGame game;

  const MinesweeperScreen({super.key, required this.game});

  @override
  State<MinesweeperScreen> createState() => _MinesweeperScreenState();
}

class _MinesweeperScreenState extends State<MinesweeperScreen> {
  StreamSubscription<GameState>? _subscription;
  late MinesweeperState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = MinesweeperState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      cells: List.generate(8, (_) => List.filled(8, CellState.hidden)),
      adjacentCounts: List.generate(8, (_) => List.filled(8, 0)),
      remainingMines: 10,
      flagMode: false,
      rows: 8,
      cols: 8,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as MinesweeperState;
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
    final rows = _currentState.rows;
    final cols = _currentState.cols;
    final scheme = Theme.of(context).colorScheme;
    final isGameOver =
        _currentState.status == GameStatus.lost ||
        _currentState.status == GameStatus.won;

    return GameScreenWrapper(
      title: 'Démineur',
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
                  'Mines: ${_currentState.remainingMines}${_currentState.flagMode ? " [Drapeau]" : ""}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: IconButton.filledTonal(
                  tooltip: 'Mode drapeau',
                  onPressed: widget.game.toggleFlagMode,
                  icon: Icon(
                    _currentState.flagMode ? Icons.flag : Icons.flag_outlined,
                  ),
                  style: _currentState.flagMode
                      ? IconButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                        )
                      : null,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cellSize = constraints.maxWidth / cols;
                      final totalHeight = cellSize * rows;

                      return Center(
                        child: SizedBox(
                          width: constraints.maxWidth,
                          height: totalHeight,
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                ),
                            itemCount: rows * cols,
                            itemBuilder: (context, index) {
                              final r = index ~/ cols;
                              final c = index % cols;
                              final cell = _currentState.cells[r][c];
                              final count = _currentState.adjacentCounts[r][c];

                              return GestureDetector(
                                onTap: () => widget.game.tapCell(r, c),
                                onLongPress: widget.game.toggleFlagMode,
                                child: Container(
                                  margin: const EdgeInsets.all(0.5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(2),
                                    color: _cellColor(
                                      cell,
                                      scheme,
                                      isGameOver,
                                      _currentState.adjacentCounts[r][c],
                                    ),
                                  ),
                                  child: Center(
                                    child: _cellContent(
                                      cell,
                                      count,
                                      scheme,
                                      cellSize,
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
          if (isGameOver)
            GameOverOverlay(
              won: _currentState.status == GameStatus.won,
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

  Color _cellColor(
    CellState cell,
    ColorScheme scheme,
    bool isGameOver,
    int count,
  ) {
    switch (cell) {
      case CellState.hidden:
        return scheme.surfaceContainerHighest;
      case CellState.revealed:
        if (count == -1) {
          return isGameOver ? Colors.red.shade400 : scheme.surface;
        }
        return scheme.surfaceContainerLowest;
      case CellState.flagged:
        return scheme.surfaceContainerHighest;
    }
  }

  Widget? _cellContent(
    CellState cell,
    int count,
    ColorScheme scheme,
    double cellSize,
  ) {
    switch (cell) {
      case CellState.hidden:
        return null;
      case CellState.revealed:
        if (count == -1) {
          return Icon(Icons.circle, size: cellSize * 0.3, color: Colors.black);
        }
        if (count > 0) {
          return Text(
            '$count',
            style: TextStyle(
              fontSize: cellSize * 0.45,
              fontWeight: FontWeight.bold,
              color: _numberColor(count),
            ),
          );
        }
        return null;
      case CellState.flagged:
        return Icon(
          Icons.flag,
          size: cellSize * 0.4,
          color: Colors.red.shade600,
        );
    }
  }

  Color _numberColor(int count) {
    switch (count) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green.shade700;
      case 3:
        return Colors.red;
      case 4:
        return Colors.indigo;
      case 5:
        return Colors.brown;
      case 6:
        return Colors.teal;
      case 7:
        return Colors.black;
      case 8:
        return Colors.grey;
      default:
        return Colors.black;
    }
  }
}
