import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../connect4_game.dart';
import '../connect4_state.dart';

class Connect4Screen extends StatefulWidget {
  final Connect4Game game;

  const Connect4Screen({super.key, required this.game});

  @override
  State<Connect4Screen> createState() => _Connect4ScreenState();
}

class _Connect4ScreenState extends State<Connect4Screen> {
  StreamSubscription<GameState>? _subscription;
  late Connect4State _currentState;
  bool _showPause = false;
  int _hoveredCol = -1;

  @override
  void initState() {
    super.initState();
    _currentState = Connect4State(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: List.generate(6, (_) => List.filled(7, 0)),
      currentPlayer: 1,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as Connect4State;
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
    final cs = Theme.of(context).colorScheme;
    final cols = 7;
    final rows = 6;
    return GameScreenWrapper(
      title: 'Puissance 4',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: List.generate(cols, (col) {
                    final isHovered = _hoveredCol == col;
                    return Expanded(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 150),
                        opacity: isHovered ? 1.0 : 0.0,
                        child: Icon(
                          Icons.arrow_drop_down,
                          color: isHovered ? Colors.red : cs.surface,
                          size: 32,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: cols / rows,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  mainAxisSpacing: 4,
                                  crossAxisSpacing: 4,
                                ),
                            itemCount: rows * cols,
                            itemBuilder: (context, index) {
                              final r = index ~/ cols;
                              final c = index % cols;
                              final cell = _currentState.board[r][c];
                              final isLast =
                                  _currentState.lastRow == r &&
                                  _currentState.lastCol == c;
                              return MouseRegion(
                                onEnter: (_) {
                                  if (_hoveredCol != c) {
                                    setState(() => _hoveredCol = c);
                                  }
                                },
                                onExit: (_) {
                                  if (_hoveredCol == c) {
                                    setState(() => _hoveredCol = -1);
                                  }
                                },
                                child: GestureDetector(
                                  onTap: () => widget.game.dropPiece(c),
                                  child: Container(
                                decoration: BoxDecoration(
                                  color: _hoveredCol == c
                                      ? cs.primaryContainer
                                      : cs.surfaceContainerHighest,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _hoveredCol == c
                                        ? cs.primary
                                        : (isLast ? cs.primary : cs.outline),
                                    width: isLast || _hoveredCol == c ? 3 : 0,
                                  ),
                                ),
                                child: cell != 0
                                    ? Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: cell == 1
                                                ? Colors.red
                                                : Colors.yellow,
                                            boxShadow: [
                                              BoxShadow(
                                                color:
                                                    (cell == 1
                                                            ? Colors.red
                                                            : Colors.yellow)
                                                        .withAlpha(150),
                                                blurRadius: 4,
                                                spreadRadius: 1,
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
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
          if (_currentState.status == GameStatus.won ||
              _currentState.status == GameStatus.lost)
            GameOverOverlay(
              won: _currentState.status == GameStatus.won,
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
