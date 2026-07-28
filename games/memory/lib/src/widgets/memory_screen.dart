import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../memory_game.dart';
import '../memory_state.dart';

class MemoryScreen extends StatefulWidget {
  final MemoryGame game;

  const MemoryScreen({super.key, required this.game});

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  StreamSubscription<GameState>? _subscription;
  late MemoryState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = MemoryState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      cards: [],
      cols: 4,
      rows: 4,
      attempts: 0,
      matchedPairs: 0,
      totalPairs: 0,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) setState(() {
        _currentState = s as MemoryState;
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
      title: 'Memory',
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
                child: Text(
                  'Paires: ${_currentState.matchedPairs}/${_currentState.totalPairs} | Tentatives: ${_currentState.attempts}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: _currentState.cards.isEmpty
                      ? const SizedBox.shrink()
                      : GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _currentState.cols,
                            mainAxisSpacing: 4,
                            crossAxisSpacing: 4,
                          ),
                          itemCount: _currentState.cards.length,
                          itemBuilder: (context, index) {
                            final card = _currentState.cards[index];
                            final isVisible =
                                card.isFlipped || card.isMatched;

                            return GestureDetector(
                              onTap: () => widget.game.flipCard(card.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                decoration: BoxDecoration(
                                  color: isVisible
                                      ? Colors.white
                                      : Colors.blue.shade600,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                                child: Center(
                                  child: isVisible
                                      ? Text(
                                          card.symbol,
                                          style: const TextStyle(fontSize: 28),
                                        )
                                      : const Icon(
                                          Icons.help_outline,
                                          color: Colors.white,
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
