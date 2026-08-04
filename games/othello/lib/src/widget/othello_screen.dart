import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../othello_game.dart';
import '../othello_state.dart';

class OthelloScreen extends StatefulWidget {
  final OthelloGame game;

  const OthelloScreen({super.key, required this.game});

  @override
  State<OthelloScreen> createState() => _OthelloScreenState();
}

class _OthelloScreenState extends State<OthelloScreen> {
  StreamSubscription<GameState>? _subscription;
  late OthelloState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = OthelloState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: [],
      currentPlayer: 1,
      validMoves: [],
      blackCount: 2,
      whiteCount: 2,
      boardSize: widget.game.boardSize,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as OthelloState;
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
    final size = _currentState.boardSize;

    return GameScreenWrapper(
      title: 'Othello',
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
                    _playerChip('Noir', Colors.black, _currentState.blackCount),
                    Text(
                      'vs',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                    _playerChip(
                      'Blanc',
                      Colors.white,
                      _currentState.whiteCount,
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
                          final cellSize = constraints.maxWidth / size;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(size, (r) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(size, (c) {
                                  final isValid = _currentState.validMoves.any(
                                    (m) => m.$1 == r && m.$2 == c,
                                  );
                                  final cell = _currentState.board.isEmpty
                                      ? 0
                                      : _currentState.board[r][c];
                                  return GestureDetector(
                                    onTap: () => widget.game.placePiece(r, c),
                                    child: Container(
                                      width: cellSize,
                                      height: cellSize,
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade700,
                                        border: Border.all(
                                          color: cs.outline,
                                          width: 0.5,
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          if (isValid)
                                            Positioned.fill(
                                              child: Container(
                                                margin: const EdgeInsets.all(4),
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: Colors.yellow
                                                        .withAlpha(180),
                                                    width: 2,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          if (cell == 1)
                                            _pieceWidget(
                                              Colors.black,
                                              cellSize,
                                            ),
                                          if (cell == 2)
                                            _pieceWidget(
                                              Colors.white,
                                              cellSize,
                                            ),
                                        ],
                                      ),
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

  Widget _playerChip(String label, Color color, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 8),
          Text('$label: $count'),
        ],
      ),
    );
  }

  Widget _pieceWidget(Color color, double size) {
    return Center(
      child: Container(
        width: size * 0.7,
        height: size * 0.7,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
