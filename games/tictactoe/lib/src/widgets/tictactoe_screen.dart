import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../tictactoe_game.dart';
import '../tictactoe_state.dart';

class TicTacToeScreen extends StatefulWidget {
  final TicTacToeGame game;

  const TicTacToeScreen({super.key, required this.game});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  StreamSubscription<GameState>? _subscription;
  late TicTacToeState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = TicTacToeState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: List.filled(9, 0),
      currentPlayer: 1,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as TicTacToeState;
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
      title: 'Tic Tac Toe',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_currentState.status == GameStatus.playing)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _currentState.playerStartsNext
                          ? 'Vous commencez'
                          : 'L\'IA commence',
                      style: TextStyle(
                        color: cs.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                AspectRatio(
                  aspectRatio: 1,
                  child: Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) {
                    final cell = _currentState.board[index];
                    return GestureDetector(
                      onTap: () => widget.game.tapCell(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: cs.outlineVariant,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: cell == 0
                              ? null
                              : Text(
                                  cell == 1 ? 'X' : 'O',
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color: cell == 1 ? cs.primary : cs.error,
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
          if (_currentState.status == GameStatus.won ||
              _currentState.status == GameStatus.lost)
            _currentState.isDraw
                ? _DrawOverlay(
                    onRestart: () => widget.game.start(),
                    onQuit: () {
                      widget.game.dispose();
                      Navigator.of(context).pop();
                    },
                  )
                : GameOverOverlay(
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
}

class _DrawOverlay extends StatelessWidget {
  final VoidCallback onRestart;
  final VoidCallback onQuit;

  const _DrawOverlay({required this.onRestart, required this.onQuit});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.handshake, size: 48, color: Colors.orange),
              const SizedBox(height: 16),
              const Text('Égalité !',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              ElevatedButton(
                  onPressed: onRestart, child: const Text('Rejouer')),
              const SizedBox(height: 8),
              OutlinedButton(
                  onPressed: onQuit, child: const Text('Quitter')),
            ],
          ),
        ),
      ),
    );
  }
}
