import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../chess_game.dart';
import '../chess_state.dart';

class ChessScreen extends StatefulWidget {
  final ChessGame game;

  const ChessScreen({super.key, required this.game});

  @override
  State<ChessScreen> createState() => _ChessScreenState();
}

class _ChessScreenState extends State<ChessScreen> {
  StreamSubscription<GameState>? _subscription;
  late ChessState _currentState;
  bool _showPause = false;

  static const _pieceSymbols = {
    1: '♙',
    2: '♘',
    3: '♗',
    4: '♖',
    5: '♕',
    6: '♔',
    -1: '♟',
    -2: '♞',
    -3: '♝',
    -4: '♜',
    -5: '♛',
    -6: '♚',
  };

  @override
  void initState() {
    super.initState();
    _currentState = ChessState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: List.generate(8, (_) => List.filled(8, 0)),
      currentPlayer: 1,
      selectedPiece: null,
      legalMoves: [],
      isCheck: false,
      isCheckmate: false,
      isStalemate: false,
      moveHistory: '',
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as ChessState;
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
      title: 'Echecs',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              if (_currentState.isCheck)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    'Echec !',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cellSize = constraints.maxWidth / 8;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(8, (r) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(8, (c) {
                                  final isLight = (r + c) % 2 == 0;
                                  final piece = _currentState.board[r][c];
                                  final isSelected =
                                      _currentState.selectedPiece != null &&
                                      _currentState.selectedPiece!.$1 == r &&
                                      _currentState.selectedPiece!.$2 == c;
                                  final isLegalTarget = _currentState.legalMoves
                                      .any((m) => m.$1 == r && m.$2 == c);

                                  return GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      if (isLegalTarget) {
                                        widget.game.movePiece(r, c);
                                      } else if (piece > 0) {
                                        widget.game.selectPiece(r, c);
                                      } else if (_currentState.selectedPiece !=
                                          null) {
                                        widget.game.deselectPiece();
                                      }
                                    },
                                    child: Container(
                                      width: cellSize,
                                      height: cellSize,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.yellow.shade200
                                            : isLight
                                            ? Colors.brown.shade100
                                            : Colors.brown.shade500,
                                        border: isSelected
                                            ? Border.all(
                                                color: Colors.orange.shade800,
                                                width: 3,
                                              )
                                            : isLegalTarget &&
                                                piece != 0
                                            ? Border.all(
                                                color: Colors.green,
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                      child: isLegalTarget && piece == 0
                                          ? Center(
                                              child: Container(
                                                width: cellSize * 0.3,
                                                height: cellSize * 0.3,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.green.withAlpha(
                                                    120,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : piece != 0
                                          ? Stack(
                                              children: [
                                                Center(
                                                  child: Text(
                                                    _pieceSymbols[piece] ?? '',
                                                    style: TextStyle(
                                                      fontSize: cellSize * 0.7,
                                                    ),
                                                  ),
                                                ),
                                                if (isLegalTarget)
                                                  Positioned.fill(
                                                    child: Center(
                                                      child: Container(
                                                        width: cellSize * 0.9,
                                                        height: cellSize * 0.9,
                                                        decoration: BoxDecoration(
                                                          shape: BoxShape
                                                              .circle,
                                                          border: Border.all(
                                                            color: Colors.red
                                                                .withAlpha(
                                                                  180,
                                                                ),
                                                            width: 3,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            )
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
}
