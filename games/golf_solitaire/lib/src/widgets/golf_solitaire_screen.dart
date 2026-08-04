import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../golf_solitaire_game.dart';
import '../golf_solitaire_state.dart';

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

Widget _buildCardFace(int card, {bool active = true, bool small = false}) {
  final s = card ~/ 13;
  final r = card % 13;
  final isRed = s < 2;
  final size = small ? 44.0 : 52.0;
  final fontSize = small ? 12.0 : 14.0;
  return Container(
    width: size,
    height: size * 1.35,
    margin: const EdgeInsets.symmetric(vertical: 1),
    decoration: BoxDecoration(
      color: active ? Colors.white : Colors.grey.shade300,
      borderRadius: BorderRadius.circular(3),
      border: Border.all(color: active ? Colors.black45 : Colors.grey.shade400),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _rankLabel(r),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: active
                ? (isRed ? Colors.red : Colors.black)
                : Colors.grey.shade500,
          ),
        ),
        Text(
          _suitSymbol(s),
          style: TextStyle(
            fontSize: fontSize,
            color: active
                ? (isRed ? Colors.red : Colors.black)
                : Colors.grey.shade500,
          ),
        ),
      ],
    ),
  );
}

Widget _buildEmptySlot({bool small = false}) {
  final size = small ? 44.0 : 52.0;
  return Container(
    width: size,
    height: size * 1.35,
    margin: const EdgeInsets.symmetric(vertical: 1),
    decoration: BoxDecoration(
      color: Colors.green.shade700,
      borderRadius: BorderRadius.circular(3),
      border: Border.all(color: Colors.green.shade900),
    ),
  );
}

class GolfSolitaireScreen extends StatefulWidget {
  final GolfSolitaireGame game;

  const GolfSolitaireScreen({super.key, required this.game});

  @override
  State<GolfSolitaireScreen> createState() => _GolfSolitaireScreenState();
}

class _GolfSolitaireScreenState extends State<GolfSolitaireScreen> {
  StreamSubscription<GameState>? _subscription;
  late GolfSolitaireState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = GolfSolitaireState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      columns: List.generate(7, (_) => []),
      stock: [],
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as GolfSolitaireState;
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
      title: 'Golf Solitaire',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 8),
              Expanded(child: _buildColumns()),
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

  Widget _buildHeader() {
    final hasStockOrWaste = _currentState.stockIndex > 0 || _currentState.waste.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => widget.game.tapStock(),
            child: Container(
              width: 52,
              height: 70,
              decoration: BoxDecoration(
                color: hasStockOrWaste
                    ? Colors.blue.shade700
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: Colors.black45),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      hasStockOrWaste ? Icons.style : Icons.refresh,
                      color: Colors.white,
                      size: 24,
                    ),
                    Text(
                      '${_currentState.stock.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          _currentState.currentStockCard != null
              ? _buildCardFace(_currentState.currentStockCard!, active: true)
              : Container(
                  width: 52,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: Colors.black45),
                  ),
                ),
          const SizedBox(width: 16),
          Text(
            'Retirés: ${_currentState.removedCount} / 35',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildColumns() {
    if (_currentState.columns.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(_currentState.columns.length, (col) {
          final column = _currentState.columns[col];
          return SizedBox(
            width: 52,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (column.isEmpty) _buildEmptySlot(),
                for (int i = column.length - 1; i >= 0; i--)
                  GestureDetector(
                    onTap: () => widget.game.tapColumn(col),
                    child: _buildCardFace(
                      column[i],
                      active: i == column.length - 1,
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
