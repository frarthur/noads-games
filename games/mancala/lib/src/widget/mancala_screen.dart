import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../mancala_game.dart';
import '../mancala_state.dart';

class MancalaScreen extends StatefulWidget {
  final MancalaGame game;

  const MancalaScreen({super.key, required this.game});

  @override
  State<MancalaScreen> createState() => _MancalaScreenState();
}

class _MancalaScreenState extends State<MancalaScreen> {
  StreamSubscription<GameState>? _subscription;
  late MancalaState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = MancalaState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      pits: List.filled(12, 4),
      storePlayer: 0,
      storeAi: 0,
      currentPlayer: 1,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as MancalaState;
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
      title: 'Mancala',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final maxW = constraints.maxWidth;
              final maxH = constraints.maxHeight;
              final storeW = (maxW * 0.12).clamp(40.0, 70.0);
              final storeH = (maxH * 0.35).clamp(80.0, 140.0);
              final pitSize = ((maxW - storeW * 2 - 64) / 6).clamp(30.0, 60.0);
              final rowH = pitSize + 8;

              return Column(
                children: [
                  SizedBox(height: (maxH - storeH - rowH * 2 - 32) / 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _storeWidget(cs, _currentState.storeAi, 'IA', storeW, storeH),
                      const SizedBox(width: 16),
                      Column(
                        children: [
                          Row(
                            children: List.generate(6, (i) {
                              final idx = 11 - i;
                              return _pitWidget(cs, idx, 11 - i, false, pitSize);
                            }),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(6, (i) {
                              return _pitWidget(cs, i, i, true, pitSize);
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      _storeWidget(cs, _currentState.storePlayer, 'Vous', storeW, storeH),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _currentState.currentPlayer == 1
                        ? 'Votre tour'
                        : 'Tour de l\'IA',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                    ),
                  ),
                ],
              );
            },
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

  Widget _pitWidget(ColorScheme cs, int idx, int displayIdx, bool isPlayer, double size) {
    final stones = _currentState.pits[idx];
    final canPlay =
        isPlayer &&
        _currentState.currentPlayer == 1 &&
        stones > 0 &&
        _currentState.status == GameStatus.playing;

    return GestureDetector(
      onTap: canPlay ? () => widget.game.pickPit(idx) : null,
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: canPlay ? cs.primaryContainer : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(size / 2),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Center(
          child: Text(
            '$stones',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: (size * 0.36).clamp(10.0, 20.0),
            ),
          ),
        ),
      ),
    );
  }

  Widget _storeWidget(ColorScheme cs, int stones, String label, double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: cs.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: (width * 0.17).clamp(8.0, 12.0), color: cs.onSurface.withAlpha(150)),
          ),
          Text(
            '$stones',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: (width * 0.4).clamp(18.0, 28.0),
            ),
          ),
        ],
      ),
    );
  }
}
