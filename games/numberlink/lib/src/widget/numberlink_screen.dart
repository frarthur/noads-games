import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../numberlink_game.dart';
import '../numberlink_state.dart';

class NumberlinkScreen extends StatefulWidget {
  final NumberlinkGame game;

  const NumberlinkScreen({super.key, required this.game});

  @override
  State<NumberlinkScreen> createState() => _NumberlinkScreenState();
}

class _NumberlinkScreenState extends State<NumberlinkScreen> {
  StreamSubscription<GameState>? _subscription;
  late NumberlinkState _currentState;
  bool _showPause = false;

  static const _pairColors = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00ACC1),
    Color(0xFFD81B60),
    Color(0xFF3949AB),
    Color(0xFFC0CA33),
    Color(0xFF6D4C41),
  ];

  Color _colorForPair(int pair, ColorScheme scheme) {
    if (pair <= 0 || pair > _pairColors.length) return scheme.primary;
    return _pairColors[pair - 1];
  }

  @override
  void initState() {
    super.initState();
    _currentState = NumberlinkState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(4, (_) => List.filled(4, 0)),
      userGrid: List.generate(4, (_) => List.filled(4, 0)),
      size: 4,
      pairs: 3,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as NumberlinkState;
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
    final size = _currentState.size;
    final scheme = Theme.of(context).colorScheme;

    return GameScreenWrapper(
      title: 'Numberlink',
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
                  'Paire: ${_currentState.selectedPair > 0 ? _currentState.selectedPair : "-"}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cellSize = constraints.maxWidth / size;
                      final pad = cellSize * 0.06;

                      return GridView.builder(
                        padding: EdgeInsets.all(pad),
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: size,
                        ),
                        itemCount: size * size,
                        itemBuilder: (context, index) {
                          final row = index ~/ size;
                          final col = index % size;
                          final puzzle = _currentState.puzzle[row][col];
                          final user = _currentState.userGrid[row][col];
                          final isEndpoint = puzzle > 0;
                          final isSelected =
                              _currentState.selectedPair > 0 &&
                              puzzle == _currentState.selectedPair;
                          final pair = isEndpoint ? puzzle : -user;
                          final color = pair > 0
                              ? _colorForPair(pair, scheme)
                              : null;

                          return GestureDetector(
                            onTap: () => widget.game.tapCell(row, col),
                            child: Container(
                              margin: EdgeInsets.all(pad),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  cellSize * 0.12,
                                ),
                                border: Border.all(
                                  color: isSelected
                                      ? color ?? scheme.primary
                                      : scheme.outlineVariant.withValues(
                                          alpha: 0.3,
                                        ),
                                  width: isSelected ? 2 : 1,
                                ),
                                color: user < 0
                                    ? color?.withValues(alpha: 0.3)
                                    : null,
                              ),
                              child: Center(
                                child: isEndpoint
                                    ? Text(
                                        '$puzzle',
                                        style: TextStyle(
                                          fontSize: cellSize * 0.35,
                                          fontWeight: FontWeight.bold,
                                          color: color,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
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
          if (_currentState.status == GameStatus.won)
            GameOverOverlay(
              won: true,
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
