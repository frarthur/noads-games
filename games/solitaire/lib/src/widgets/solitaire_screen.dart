import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../solitaire_game.dart';
import '../solitaire_state.dart';

String _rankLabel(int rank) {
  switch (rank) {
    case 0: return 'A';
    case 10: return 'J';
    case 11: return 'Q';
    case 12: return 'K';
    default: return '${rank + 1}';
  }
}

String _suitSymbol(int suit) {
  switch (suit) {
    case 0: return '\u2665';
    case 1: return '\u2666';
    case 2: return '\u2663';
    case 3: return '\u2660';
    default: return '';
  }
}

class SolitaireScreen extends StatefulWidget {
  final SolitaireGame game;
  const SolitaireScreen({super.key, required this.game});
  @override State<SolitaireScreen> createState() => _SolitaireScreenState();
}

class _SolitaireScreenState extends State<SolitaireScreen> {
  StreamSubscription<GameState>? _subscription;
  late SolitaireState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = SolitaireState(
      status: GameStatus.idle, score: 0, elapsedTime: Duration.zero,
      tableau: [], foundations: [], stock: CardPile(id: 0, type: PileType.stock),
      waste: CardPile(id: 0, type: PileType.waste),
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) setState(() { _currentState = s as SolitaireState; _showPause = false; });
    });
  }

  @override void dispose() { _subscription?.cancel(); super.dispose(); }

  Widget _card(BuildContext ctx, int card, double w, double h, {bool selected = false, bool faceDown = false, VoidCallback? onTap}) {
    if (faceDown) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: w, height: h,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.primary,
            borderRadius: BorderRadius.circular(w * 0.08),
            border: Border.all(color: Theme.of(ctx).colorScheme.primary.withValues(alpha: 0.5)),
          ),
          child: Center(child: Icon(Icons.grid_view_rounded, size: w * 0.5, color: Theme.of(ctx).colorScheme.onPrimary.withValues(alpha: 0.4))),
        ),
      );
    }
    final s = card ~/ 13; final r = card % 13; final isRed = s < 2;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: w, height: h, margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: selected ? Colors.yellow.shade100 : Theme.of(ctx).colorScheme.surface,
          borderRadius: BorderRadius.circular(w * 0.08),
          border: Border.all(color: selected ? Colors.amber : Theme.of(ctx).colorScheme.outline, width: selected ? 2 : 1),
        ),
        child: FittedBox(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(_rankLabel(r), style: TextStyle(fontWeight: FontWeight.bold, color: isRed ? Colors.red : Theme.of(ctx).colorScheme.onSurface)),
            Text(_suitSymbol(s), style: TextStyle(color: isRed ? Colors.red : Theme.of(ctx).colorScheme.onSurface)),
          ]),
        ),
      ),
    );
  }

  Widget _emptySlot(BuildContext ctx, double w, double h) {
    return Container(
      width: w, height: h, margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(w * 0.08),
        border: Border.all(color: Theme.of(ctx).colorScheme.outlineVariant, width: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GameScreenWrapper(
      title: 'Solitaire',
      scoreWidget: GameScoreDisplay(score: _currentState.score),
      onPause: () { widget.game.pause(); setState(() => _showPause = true); },
      child: Stack(children: [
        LayoutBuilder(builder: (ctx, constraints) {
          final colW = (constraints.maxWidth - 8) / 7;
          final cardW = colW - 4;
          final cardH = cardW * 1.4;
          final fdOffset = cardH * 0.22;
          final fuOffset = cardH * 0.30;

          return Column(children: [
            _buildTopRow(ctx, cardW, cardH),
            Expanded(child: _buildTableau(ctx, cardW, cardH, fdOffset, fuOffset)),
            _buildBottomBar(),
          ]);
        }),
        if (_showPause) GamePauseOverlay(
          onResume: () { widget.game.resume(); setState(() => _showPause = false); },
          onRestart: () { widget.game.start(); setState(() => _showPause = false); },
          onQuit: () { widget.game.dispose(); Navigator.of(context).pop(); },
        ),
        if (_currentState.status == GameStatus.won) GameOverOverlay(
          won: true, score: _currentState.score,
          onRestart: () => widget.game.start(),
          onQuit: () { widget.game.dispose(); Navigator.of(context).pop(); },
        ),
      ]),
    );
  }

  Widget _buildTopRow(BuildContext ctx, double w, double h) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(children: [
        const Spacer(),
        GestureDetector(
          onTap: () => widget.game.tapStock(),
          child: _currentState.stock.cards.isNotEmpty
              ? _card(ctx, 0, w, h, faceDown: true)
              : Container(
                  width: w, height: h, margin: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(w * 0.08),
                    border: Border.all(color: Theme.of(ctx).colorScheme.outlineVariant, width: 1),
                    color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                  ),
                  child: Icon(Icons.refresh, size: w * 0.4, color: Theme.of(ctx).colorScheme.primary),
                ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: () => widget.game.tapWaste(),
          child: _currentState.waste.cards.isNotEmpty
              ? _card(ctx, _currentState.waste.cards.last, w, h, selected: _currentState.selectedPileId == _currentState.waste.id)
              : _emptySlot(ctx, w, h),
        ),
        const Spacer(flex: 2),
        ..._currentState.foundations.map((f) {
          final sel = _currentState.selectedPileId == f.id;
          final idx = _currentState.foundations.indexWhere((x) => x.id == f.id);
          return GestureDetector(
            onTap: () => widget.game.tapFoundation(idx),
            child: f.cards.isNotEmpty ? _card(ctx, f.cards.last, w, h, selected: sel) : _emptySlot(ctx, w, h),
          );
        }),
      ]),
    );
  }

  Widget _buildTableau(BuildContext ctx, double w, double h, double fdOff, double fuOff) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _currentState.tableau.asMap().entries.map((entry) {
            final colIdx = entry.key;
            final pile = entry.value;
            final isSel = _currentState.selectedPileId == pile.id;
            final isEmpty = pile.cards.isEmpty && pile.faceDown.isEmpty;
            if (isEmpty) {
              return GestureDetector(
                onTap: () => widget.game.tapTableau(colIdx),
                child: Container(width: w + 4, child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: _emptySlot(ctx, w, h),
                )),
              );
            }
            final fdCount = pile.faceDown.length;
            final fuCount = pile.cards.length;
            final stackH = fdCount * fdOff + fuCount * fuOff + h;
            return Container(
              width: w + 4,
              height: stackH,
              child: Stack(clipBehavior: Clip.none, children: [
                for (int i = 0; i < fdCount; i++)
                  Positioned(
                    top: i * fdOff,
                    left: 2, child: _card(ctx, 0, w, h, faceDown: true,
                      onTap: null),
                  ),
                for (int i = 0; i < fuCount; i++)
                  Positioned(
                    top: fdCount * fdOff + i * fuOff,
                    left: 2, child: _card(ctx, pile.cards[i], w, h,
                      selected: isSel && i >= (_currentState.selectedCardIndex ?? 0),
                      onTap: () => widget.game.tapTableau(colIdx, i)),
                  ),
              ]),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('Coups: ${_currentState.moves}', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () => widget.game.undo(),
          icon: const Icon(Icons.undo), label: const Text('Annuler'),
        ),
      ]),
    );
  }
}
