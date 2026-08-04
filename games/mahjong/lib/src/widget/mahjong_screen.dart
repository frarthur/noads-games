import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../mahjong_game.dart';
import '../mahjong_state.dart';

class MahjongScreen extends StatefulWidget {
  final MahjongGame game;

  const MahjongScreen({super.key, required this.game});

  @override
  State<MahjongScreen> createState() => _MahjongScreenState();
}

class _MahjongScreenState extends State<MahjongScreen> {
  StreamSubscription<GameState>? _subscription;
  late MahjongState _currentState;
  bool _showPause = false;

  static const _valueSymbols = [
    '🀇',
    '🀈',
    '🀉',
    '🀊',
    '🀋',
    '🀌',
    '🀍',
    '🀎',
    '🀏',
    '🀐',
    '🀑',
    '🀒',
    '🀓',
    '🀔',
    '🀕',
    '🀖',
    '🀗',
    '🀘',
  ];

  @override
  void initState() {
    super.initState();
    _currentState = MahjongState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      tiles: [],
      removedPairs: 0,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as MahjongState;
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
      title: 'Mahjong Solitaire',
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
                  'Paires: ${_currentState.removedPairs}/18',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: _currentState.tiles.isEmpty
                          ? const SizedBox.shrink()
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final cellSize = constraints.maxWidth / 6;
                                return Stack(
                                  children: _currentState.tiles
                                      .where((t) => !t.removed)
                                      .map((tile) {
                                        final left = tile.col * cellSize;
                                        final top = tile.row * cellSize;
                                        final isSelected =
                                            widget.game.selected != null &&
                                            widget.game.selected!.id == tile.id;
                                        final isFree =
                                            widget.game.isTileFree(tile);

                                        return Positioned(
                                          left: left,
                                          top: top,
                                          child: GestureDetector(
                                            onTap: () =>
                                                widget.game.selectTile(tile),
                                            child: Container(
                                              width: cellSize,
                                              height: cellSize,
                                              padding: const EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? cs.primaryContainer
                                                    : cs.surfaceContainerHighest,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? cs.primary
                                                      : cs.outlineVariant,
                                                  width: isSelected ? 2 : 1,
                                                ),
                                              ),
                                              child: Opacity(
                                                opacity: isFree ? 1.0 : 0.35,
                                                child: Center(
                                                  child: Text(
                                                    _valueSymbols[tile.value],
                                                    style: TextStyle(
                                                      fontSize: cellSize * 0.32,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      })
                                      .toList(),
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
