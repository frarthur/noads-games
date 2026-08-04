import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../checkers_game.dart';
import '../checkers_state.dart';

class CheckersScreen extends StatefulWidget {
  final CheckersGame game;

  const CheckersScreen({super.key, required this.game});

  @override
  State<CheckersScreen> createState() => _CheckersScreenState();
}

class _CheckersScreenState extends State<CheckersScreen> {
  StreamSubscription<GameState>? _subscription;
  late CheckersState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = CheckersState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: List.generate(8, (_) => List.filled(8, 0)),
      currentPlayer: 1,
      selectedPiece: null,
      mustJump: false,
      redCount: 12,
      blackCount: 12,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as CheckersState;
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

    return GameScreenWrapper(
      title: 'Dames',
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
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      'Rouges: ${_currentState.redCount}',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Noirs: ${_currentState.blackCount}',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cellSize = constraints.maxWidth / 8;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(8, (r) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(8, (c) {
                                  final isDark = (r + c) % 2 == 1;
                                  final piece = _currentState.board[r][c];
                                  final isSelected =
                                      _currentState.selectedPiece != null &&
                                      _currentState.selectedPiece!.$1 == r &&
                                      _currentState.selectedPiece!.$2 == c;

                                  return GestureDetector(
                                    onTap: () {
                                      if (isSelected) {
                                        widget.game.movePiece(r, c);
                                        return;
                                      }
                                      if (piece == CheckersGame.redMan ||
                                          piece == CheckersGame.redKing) {
                                        widget.game.selectPiece(r, c);
                                      }
                                    },
                                    child: Container(
                                      width: cellSize,
                                      height: cellSize,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.brown.shade400
                                            : Colors.brown.shade100,
                                        border: isSelected
                                            ? Border.all(
                                                color: Colors.yellow,
                                                width: 3,
                                              )
                                            : null,
                                      ),
                                      child: isDark
                                          ? _pieceWidget(piece, cellSize, cs)
                                          : null,
                                    ),
                                  );
                                }),
                              );
                            }),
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

  Widget _pieceWidget(int piece, double size, ColorScheme cs) {
    if (piece == 0) return const SizedBox.shrink();
    final isRed = piece == CheckersGame.redMan || piece == CheckersGame.redKing;
    final isKing =
        piece == CheckersGame.redKing || piece == CheckersGame.blackKing;
    final color = isRed ? Colors.red : Colors.black;
    final borderColor = isRed ? Colors.red.shade900 : Colors.grey.shade800;

    return Center(
      child: Container(
        width: size * 0.7,
        height: size * 0.7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 2,
              offset: const Offset(1, 1),
            ),
          ],
        ),
        child: isKing
            ? Center(
                child: Icon(Icons.star, color: Colors.yellow, size: size * 0.4),
              )
            : null,
      ),
    );
  }
}
