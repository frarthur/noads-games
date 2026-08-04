import 'dart:async';
import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../dominoes_game.dart';
import '../dominoes_state.dart';

class DominoesScreen extends StatefulWidget {
  final DominoesGame game;

  const DominoesScreen({super.key, required this.game});

  @override
  State<DominoesScreen> createState() => _DominoesScreenState();
}

class _DominoesScreenState extends State<DominoesScreen> {
  StreamSubscription<GameState>? _subscription;
  late DominoesState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = DominoesState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      playerHand: [],
      aiHand: [],
      boardTiles: [],
      leftEnd: -1,
      rightEnd: -1,
      boneyardCount: 14,
      currentPlayer: 1,
      playerCount: 7,
      aiCount: 7,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as DominoesState;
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
      title: 'Dominos',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              _buildBoard(cs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Adversaire: ${_currentState.aiCount}',
                      style: TextStyle(color: cs.onSurface.withAlpha(150), fontSize: 12),
                    ),
                    Text(
                      'Pioche: ${_currentState.boneyardCount}',
                      style: TextStyle(color: cs.onSurface.withAlpha(150), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Divider(),
              _buildPlayerHand(cs),
              Padding(
                padding: const EdgeInsets.all(12),
                child: ElevatedButton.icon(
                  onPressed: _currentState.status == GameStatus.playing &&
                          _currentState.currentPlayer == 1
                      ? () => widget.game.drawTile()
                      : null,
                  icon: const Icon(Icons.inventory, size: 18),
                  label: const Text('Piocher'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(120, 40),
                  ),
                ),
              ),
              const SizedBox(height: 8),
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

  Widget _buildBoard(ColorScheme cs) {
    final tiles = _currentState.boardTiles;
    final isEmpty = tiles.isEmpty;

    return Container(
      height: 120,
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2E7D32),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1B5E20), width: 3),
      ),
      child: isEmpty
          ? const Center(
              child: Text(
                'Jouez le premier domino',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            )
          : Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: tiles.map((t) => _boardTile(t)).toList(),
                ),
              ),
            ),
    );
  }

  Widget _boardTile((int, int) tile) {
    final tileW = 44.0;
    final tileH = tileW * 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: SizedBox(
        width: tileW,
        height: tileH,
        child: Column(
          children: [
            Expanded(child: _pipSquare(tile.$1, tileW)),
            Container(
              height: 1,
              width: tileW * 0.7,
              color: Colors.black54,
            ),
            Expanded(child: _pipSquare(tile.$2, tileW)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerHand(ColorScheme cs) {
    final hand = _currentState.playerHand;
    if (hand.isEmpty) {
      return const Expanded(
        child: Center(child: Text('Main vide - vous avez gagn\u00e9 !')),
      );
    }

    final canPlay = _currentState.status == GameStatus.playing &&
        _currentState.currentPlayer == 1;

    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = hand.length.clamp(1, 4);
          final tileW = (constraints.maxWidth - 40) / cols;
          final tileH = tileW * 1.8;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: List.generate(hand.length, (i) {
                final tile = hand[i];
                final playable = canPlay && widget.game.canPlay(tile);
                return GestureDetector(
                  onTap: playable ? () => widget.game.playTile(i) : null,
                  child: Opacity(
                    opacity: playable ? 1.0 : 0.5,
                    child: SizedBox(
                      width: tileW,
                      height: tileH,
                      child: _dominoCard(tile, playable),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _dominoCard((int, int) tile, bool playable) {
    return Card(
      elevation: playable ? 3 : 1,
      color: playable ? Colors.white : const Color(0xFFE0E0E0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: playable ? Colors.black45 : Colors.black12,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Expanded(child: Center(child: _pipSquare(tile.$1, double.infinity))),
          Container(height: 1, color: Colors.black26),
          Expanded(child: Center(child: _pipSquare(tile.$2, double.infinity))),
        ],
      ),
    );
  }

  Widget _pipSquare(int value, double size) {
    if (value < 0 || value > 6) {
      return const SizedBox.shrink();
    }

    final dotW = 6.0;
    final pipPaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.fill;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite ? constraints.maxWidth : 44.0;
        final h = constraints.maxHeight.isFinite ? constraints.maxHeight : w;
        final cx = w / 2;
        final cy = h / 2;
        final ox = w * 0.22;
        final oy = h * 0.22;

        return CustomPaint(
          size: Size(w, h),
          painter: _PipPainter(
            value: value,
            cx: cx,
            cy: cy,
            ox: ox,
            oy: oy,
            dotRadius: dotW / 2,
            pipPaint: pipPaint,
          ),
        );
      },
    );
  }
}

class _PipPainter extends CustomPainter {
  final int value;
  final double cx;
  final double cy;
  final double ox;
  final double oy;
  final double dotRadius;
  final Paint pipPaint;

  _PipPainter({
    required this.value,
    required this.cx,
    required this.cy,
    required this.ox,
    required this.oy,
    required this.dotRadius,
    required this.pipPaint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dots = _pipPositions(value, cx, cy, ox, oy);
    for (final d in dots) {
      canvas.drawCircle(Offset(d.dx, d.dy), dotRadius, pipPaint);
    }
  }

  List<Offset> _pipPositions(int v, double cx, double cy, double ox, double oy) {
    switch (v) {
      case 1:
        return [Offset(cx, cy)];
      case 2:
        return [Offset(cx - ox, cy - oy), Offset(cx + ox, cy + oy)];
      case 3:
        return [Offset(cx - ox, cy - oy), Offset(cx, cy), Offset(cx + ox, cy + oy)];
      case 4:
        return [
          Offset(cx - ox, cy - oy),
          Offset(cx + ox, cy - oy),
          Offset(cx - ox, cy + oy),
          Offset(cx + ox, cy + oy),
        ];
      case 5:
        return [
          Offset(cx - ox, cy - oy),
          Offset(cx + ox, cy - oy),
          Offset(cx, cy),
          Offset(cx - ox, cy + oy),
          Offset(cx + ox, cy + oy),
        ];
      case 6:
        return [
          Offset(cx - ox, cy - oy),
          Offset(cx - ox, cy),
          Offset(cx - ox, cy + oy),
          Offset(cx + ox, cy - oy),
          Offset(cx + ox, cy),
          Offset(cx + ox, cy + oy),
        ];
      default:
        return [];
    }
  }

  @override
  bool shouldRepaint(_PipPainter oldDelegate) => oldDelegate.value != value;
}
