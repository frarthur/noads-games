import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../pyramid_solitaire_game.dart';
import '../pyramid_solitaire_state.dart';

String _rankLabel(int rank) {
  switch (rank) {
    case 0:
      return 'A';
    case 10:
      return 'J';
    case 11:
      return 'Q';
    case 12:
      return 'K';
    default:
      return '${rank + 1}';
  }
}

String _suitSymbol(int suit) {
  switch (suit) {
    case 0:
      return '\u2665';
    case 1:
      return '\u2666';
    case 2:
      return '\u2663';
    case 3:
      return '\u2660';
    default:
      return '';
  }
}

Widget _buildCardFace(int card, {bool selected = false, bool small = false}) {
  final s = card ~/ 13;
  final r = card % 13;
  final isRed = s < 2;
  final size = small ? 40.0 : 48.0;
  final fontSize = small ? 12.0 : 14.0;
  return Container(
    width: size,
    height: size * 1.35,
    decoration: BoxDecoration(
      color: selected ? Colors.yellow.shade100 : Colors.white,
      borderRadius: BorderRadius.circular(3),
      border: Border.all(
        color: selected ? Colors.amber : Colors.black45,
        width: selected ? 2 : 1,
      ),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _rankLabel(r),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: isRed ? Colors.red : Colors.black,
          ),
        ),
        Text(
          _suitSymbol(s),
          style: TextStyle(
            fontSize: fontSize,
            color: isRed ? Colors.red : Colors.black,
          ),
        ),
      ],
    ),
  );
}

class PyramidSolitaireScreen extends StatefulWidget {
  final PyramidSolitaireGame game;

  const PyramidSolitaireScreen({super.key, required this.game});

  @override
  State<PyramidSolitaireScreen> createState() => _PyramidSolitaireScreenState();
}

class _PyramidSolitaireScreenState extends State<PyramidSolitaireScreen> {
  StreamSubscription<GameState>? _subscription;
  late PyramidSolitaireState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = PyramidSolitaireState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      pyramid: [],
      stock: [],
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as PyramidSolitaireState;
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
      title: 'Pyramid Solitaire',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              _buildStockArea(),
              const SizedBox(height: 8),
              Expanded(child: _buildPyramid()),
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

  Widget _buildStockArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => widget.game.tapStock(),
            child: Container(
              width: 48,
              height: 65,
              decoration: BoxDecoration(
                color: _currentState.stockIndex > 0
                    ? Colors.blue.shade700
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: Colors.black45),
              ),
              child: const Center(
                child: Icon(Icons.arrow_upward, color: Colors.white, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _currentState.stockTop != null
              ? _buildCardFace(_currentState.stockTop!, selected: _currentState.stockSelected)
              : Container(
                  width: 48,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: Colors.black45),
                  ),
                ),
          const SizedBox(width: 12),
          Text(
            'Pioche: ${_currentState.stockIndex}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildPyramid() {
    final items = _currentState.pyramid;
    if (items.isEmpty) return const SizedBox.shrink();

    const cardW = 48.0;
    const cardH = 65.0;
    const overlapY = 22.0;
    const overlapX = 6.0;

    final maxRowWidth = (cardW * 7) - (overlapX * 6);
    final totalHeight = (cardH * 7) - (overlapY * 6);

    return Center(
      child: SizedBox(
        width: maxRowWidth + 16,
        height: totalHeight + 16,
        child: Stack(
          children: items.asMap().entries.map((entry) {
            final index = entry.key;
            final pc = entry.value;
            if (pc.removed) return const SizedBox.shrink();

            final selectable = _isUncovered(index, items);

            final top = pc.row * (cardH - overlapY);
            final cardsInRow = pc.row + 1;
            final rowWidth =
                (cardW * cardsInRow) - (overlapX * (cardsInRow - 1));
            final leftOffset = (maxRowWidth - rowWidth) / 2;
            final left = leftOffset + pc.col * (cardW - overlapX);

            final isSelected = _currentState.firstSelectedIndex == index;

            return Positioned(
              left: left,
              top: top,
              child: GestureDetector(
                onTap: selectable
                    ? () => widget.game.tapPyramidCard(index)
                    : null,
                child: Opacity(
                  opacity: selectable ? 1.0 : 0.5,
                  child: _buildCardFace(
                    pc.card,
                    selected: isSelected,
                    small: true,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  bool _isUncovered(int index, List<PyramidCard> items) {
    final pc = items[index];
    for (int i = 0; i < items.length; i++) {
      if (i == index) continue;
      final other = items[i];
      if (other.removed) continue;
      if (other.row == pc.row + 1 &&
          (other.col == pc.col || other.col == pc.col + 1)) {
        return false;
      }
    }
    return true;
  }
}
