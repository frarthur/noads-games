import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../peg_solitaire_game.dart';
import '../peg_solitaire_state.dart';

class PegSolitaireScreen extends StatefulWidget {
  final PegSolitaireGame game;

  const PegSolitaireScreen({super.key, required this.game});

  @override
  State<PegSolitaireScreen> createState() => _PegSolitaireScreenState();
}

class _PegSolitaireScreenState extends State<PegSolitaireScreen> {
  StreamSubscription<GameState>? _subscription;
  late PegSolitaireState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = PegSolitaireState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: [],
      moveCount: 0,
      pegsRemaining: 0,
      totalPegs: 0,
      boardSize: 7,
      validMask: [],
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as PegSolitaireState;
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
    final board = _currentState.board;
    final validMask = _currentState.validMask;
    if (board.isEmpty || validMask.isEmpty) return const SizedBox.shrink();

    return GameScreenWrapper(
      title: 'Solitaire',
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Pions: ${_currentState.pegsRemaining}/${_currentState.totalPegs}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Coups: ${_currentState.moveCount}',
                      style: Theme.of(context).textTheme.bodyMedium,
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
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: size,
                          mainAxisSpacing: 2,
                          crossAxisSpacing: 2,
                        ),
                        itemCount: size * size,
                        itemBuilder: (context, index) {
                          final r = index ~/ size;
                          final c = index % size;
                          if (!validMask[r][c]) {
                            return const SizedBox.shrink();
                          }
                          final hasPeg = board[r][c];
                          final isSelected =
                              _currentState.selectedRow == r &&
                              _currentState.selectedCol == c;

                          return GestureDetector(
                            onTap: () => widget.game.tapCell(r, c),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hasPeg
                                    ? isSelected
                                          ? cs.primary
                                          : cs.primaryContainer
                                    : cs.surfaceContainerHighest,
                                border: Border.all(
                                  color: isSelected
                                      ? cs.primary
                                      : cs.outlineVariant,
                                  width: isSelected ? 3 : 1,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: ElevatedButton.icon(
                  onPressed: _currentState.movesHistory.isEmpty
                      ? null
                      : () => widget.game.undo(),
                  icon: const Icon(Icons.undo),
                  label: const Text('Annuler'),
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
