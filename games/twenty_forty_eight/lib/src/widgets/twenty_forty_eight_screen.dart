import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../twenty_forty_eight_game.dart';
import '../twenty_forty_eight_state.dart';

class TwentyFortyEightScreen extends StatefulWidget {
  final TwentyFortyEightGame game;

  const TwentyFortyEightScreen({super.key, required this.game});

  @override
  State<TwentyFortyEightScreen> createState() => _TwentyFortyEightScreenState();
}

class _TwentyFortyEightScreenState extends State<TwentyFortyEightScreen> {
  StreamSubscription<GameState>? _subscription;
  late TwentyFortyEightState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = TwentyFortyEightState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      grid: List.generate(4, (_) => List.filled(4, 0)),
      size: 4,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as TwentyFortyEightState;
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

  Color _tileColor(int value) {
    switch (value) {
      case 2:
        return const Color(0xFFEEE4DA);
      case 4:
        return const Color(0xFFEDE0C8);
      case 8:
        return const Color(0xFFF2B179);
      case 16:
        return const Color(0xFFF59563);
      case 32:
        return const Color(0xFFF67C5F);
      case 64:
        return const Color(0xFFF65E3B);
      case 128:
        return const Color(0xFFEDCF72);
      case 256:
        return const Color(0xFFEDCC61);
      case 512:
        return const Color(0xFFEDC850);
      case 1024:
        return const Color(0xFFEDC53F);
      case 2048:
        return const Color(0xFFEDC22E);
      default:
        return const Color(0xFF3C3A32);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScreenWrapper(
      title: '2048',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBADA0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(4),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _currentState.size,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: _currentState.size * _currentState.size,
                    itemBuilder: (context, index) {
                      final x = index % _currentState.size;
                      final y = index ~/ _currentState.size;
                      final value = _currentState.grid[y][x];
                      final isNew = _currentState.newTiles.isNotEmpty &&
                          _currentState.newTiles[y][x];
                      final isMerged = _currentState.mergedTiles.isNotEmpty &&
                          _currentState.mergedTiles[y][x];

                      Widget tile = Container(
                        decoration: BoxDecoration(
                          color: _tileColor(value),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Center(
                          child: Text(
                            value > 0 ? '$value' : '',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: value <= 4
                                  ? const Color(0xFF776E65)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      );

                      if (!isNew && !isMerged) {
                        return tile;
                      }

                      final double begin = isNew ? 0.0 : 0.8;
                      return TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: begin, end: 1.0),
                        duration: const Duration(milliseconds: 200),
                        curve: isNew ? Curves.easeOutBack : Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: child,
                          );
                        },
                        child: tile,
                      );
                    },
                  ),
                ),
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
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (d) {
                if (_currentState.status != GameStatus.playing) return;
                if ((d.primaryVelocity ?? 0) > 0) { widget.game.swipe(SwipeDirection.right); }
                else { widget.game.swipe(SwipeDirection.left); }
              },
              onVerticalDragEnd: (d) {
                if (_currentState.status != GameStatus.playing) return;
                if ((d.primaryVelocity ?? 0) < 0) { widget.game.swipe(SwipeDirection.up); }
                else { widget.game.swipe(SwipeDirection.down); }
              },
            ),
          ),
        ],
      ),
    );
  }
}
