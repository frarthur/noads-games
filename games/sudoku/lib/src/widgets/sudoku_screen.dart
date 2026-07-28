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
      if (mounted) setState(() {
        _currentState = s as SudokuState;
        _showPause = false;
      });
    });
    widget.game.init();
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
                        final isSelected = _currentState.selectedRow == row &&
                            _currentState.selectedCol == col;
                        final isSameRegion =
                            _currentState.selectedRow != null &&
                                _currentState.selectedCol != null &&
                                row ~/ 3 == _currentState.selectedRow! ~/ 3 &&
                                col ~/ 3 == _currentState.selectedCol! ~/ 3;

                        return GestureDetector(
                          onTap: () => widget.game.selectCell(row, col),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.grey.shade400,
                                width: 0.5,
                              ),
                              color: isSelected
                                  ? Colors.blue.shade100
                                  : isSameRegion
                                      ? Colors.blue.shade50
                                      : null,
                            ),
                            child: Center(
                              child: Text(
                                value != null ? '$value' : '',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: isGiven
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isGiven ? Colors.black : Colors.blue,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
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
                          if (num == 0) {
                            widget.game.eraseCell(
                              _currentState.selectedRow!,
                              _currentState.selectedCol!,
                            );
                          } else {
                            widget.game.placeNumber(
                              _currentState.selectedRow!,
                              _currentState.selectedCol!,
                              num,
                            );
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
          if (_currentState.status == GameStatus.idle)
            Center(
              child: ElevatedButton.icon(
                onPressed: () => widget.game.start(),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Jouer'),
              ),
            ),
          if (_showPause)
            GamePauseOverlay(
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
