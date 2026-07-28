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
    final initialGrid = List.generate(
      widget.game.state is TwentyFortyEightState
          ? (widget.game.state as TwentyFortyEightState).size
          : 4,
      (_) => List.filled(4, 0),
    );
    _currentState = TwentyFortyEightState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      grid: initialGrid,
      size: initialGrid.length,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) setState(() {
        _currentState = s as TwentyFortyEightState;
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

  Color _tileColor(int value) {
    switch (value) {
      case 2: return const Color(0xFFEEE4DA);
      case 4: return const Color(0xFFEDE0C8);
      case 8: return const Color(0xFFF2B179);
      case 16: return const Color(0xFFF59563);
      case 32: return const Color(0xFFF67C5F);
      case 64: return const Color(0xFFF65E3B);
      case 128: return const Color(0xFFEDCF72);
      case 256: return const Color(0xFFEDCC61);
      case 512: return const Color(0xFFEDC850);
      case 1024: return const Color(0xFFEDC53F);
      case 2048: return const Color(0xFFEDC22E);
      default: return const Color(0xFF3C3A32);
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
          GestureDetector(
            onHorizontalDragEnd: (d) {
              if (_currentState.status != GameStatus.playing) return;
              if ((d.primaryVelocity ?? 0) > 0) {
                widget.game.swipe(SwipeDirection.right);
              } else {
                widget.game.swipe(SwipeDirection.left);
              }
            },
            onVerticalDragEnd: (d) {
              if (_currentState.status != GameStatus.playing) return;
              if ((d.primaryVelocity ?? 0) > 0) {
                widget.game.swipe(SwipeDirection.down);
              } else {
                widget.game.swipe(SwipeDirection.up);
              }
            },
            child: Center(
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
                      return Container(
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
                    },
                  ),
                ),
              ),
            ),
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
          if (_currentState.status == GameStatus.won || _currentState.status == GameStatus.lost)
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
