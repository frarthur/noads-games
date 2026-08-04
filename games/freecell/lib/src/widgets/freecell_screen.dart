import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../freecell_game.dart';
import '../freecell_state.dart';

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

Widget _buildCardFace(int card, {bool selected = false}) {
  final s = card ~/ 13;
  final r = card % 13;
  final isRed = s < 2;
  return Container(
    width: 46,
    height: 64,
    margin: const EdgeInsets.symmetric(vertical: 1),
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
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isRed ? Colors.red : Colors.black,
          ),
        ),
        Text(
          _suitSymbol(s),
          style: TextStyle(
            fontSize: 15,
            color: isRed ? Colors.red : Colors.black,
          ),
        ),
      ],
    ),
  );
}

Widget _buildEmptySlot() {
  return Container(
    width: 46,
    height: 64,
    margin: const EdgeInsets.symmetric(vertical: 1),
    decoration: BoxDecoration(
      color: Colors.green.shade700,
      borderRadius: BorderRadius.circular(3),
      border: Border.all(color: Colors.green.shade900),
    ),
  );
}

class FreeCellScreen extends StatefulWidget {
  final FreeCellGame game;

  const FreeCellScreen({super.key, required this.game});

  @override
  State<FreeCellScreen> createState() => _FreeCellScreenState();
}

class _FreeCellScreenState extends State<FreeCellScreen> {
  StreamSubscription<GameState>? _subscription;
  late FreeCellState _currentState;
  bool _showPause = false;

  static const int srcTableau = 0;
  static const int srcFreeCell = 1;
  static const int srcFoundation = 2;

  @override
  void initState() {
    super.initState();
    _currentState = FreeCellState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      tableau: List.generate(8, (_) => []),
      freeCells: List.filled(4, null),
      foundations: List.generate(4, (_) => []),
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as FreeCellState;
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
      title: 'FreeCell',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              _buildTopSection(),
              const SizedBox(height: 8),
              Expanded(child: _buildTableau()),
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

  Widget _buildTopSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ...List.generate(4, (i) {
                final cell = _currentState.freeCells[i];
                final isSelected =
                    _currentState.selectedSourceType == srcFreeCell &&
                    _currentState.selectedSourceIndex == i;
                return GestureDetector(
                  onTap: () => widget.game.tapFreeCell(i),
                  child: cell != null
                      ? _buildCardFace(cell, selected: isSelected)
                      : _buildEmptySlot(),
                );
              }),
              const Spacer(),
              ...List.generate(4, (i) {
                final f = _currentState.foundations[i];
                final isSelected =
                    _currentState.selectedSourceType == srcFoundation &&
                    _currentState.selectedSourceIndex == i;
                return GestureDetector(
                  onTap: () => widget.game.tapFoundation(i),
                  child: f.isNotEmpty
                      ? _buildCardFace(f.last, selected: isSelected)
                      : _buildEmptySlot(),
                );
              }),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Coups: ${_currentState.moves}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableau() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(8, (col) {
          final column = _currentState.tableau[col];
          final isSelected =
              _currentState.selectedSourceType == srcTableau &&
              _currentState.selectedSourceIndex == col;
          return SizedBox(
            width: 50,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (column.isEmpty)
                  GestureDetector(
                    onTap: () => widget.game.tapTableau(col),
                    child: _buildEmptySlot(),
                  ),
                for (int i = 0; i < column.length; i++)
                  GestureDetector(
                    onTap: () => widget.game.tapTableau(col),
                    child: _buildCardFace(
                      column[i],
                      selected: isSelected && i == column.length - 1,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
