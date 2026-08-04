import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../kakuro_game.dart';
import '../kakuro_state.dart';

class KakuroScreen extends StatefulWidget {
  final KakuroGame game;

  const KakuroScreen({super.key, required this.game});

  @override
  State<KakuroScreen> createState() => _KakuroScreenState();
}

class _KakuroScreenState extends State<KakuroScreen> {
  StreamSubscription<GameState>? _subscription;
  late KakuroState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = KakuroState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      cells: List.generate(4, (_) => <KakuroCell>[]),
      rows: 4,
      cols: 4,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as KakuroState;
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
    final scheme = Theme.of(context).colorScheme;
    final cells = _currentState.cells;
    final rows = cells.length;
    final cols = cells.isNotEmpty ? cells[0].length : 0;
    final selRow = widget.game.selectedRow;
    final selCol = widget.game.selectedCol;

    return GameScreenWrapper(
      title: 'Kakuro',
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
                  'Score: ${_currentState.score}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = constraints.maxWidth / (cols + 0.5);
                      return Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: SizedBox(
                                width: size * cols,
                                height: size * rows,
                                child: GridView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: cols,
                                      ),
                                  itemCount: rows * cols,
                                  itemBuilder: (context, index) {
                                    final r = index ~/ cols;
                                    final c = index % cols;
                                    final cell = cells[r][c];
                                    final isSelected =
                                        selRow == r && selCol == c;

                                    return GestureDetector(
                                      onTap: () => widget.game.selectCell(r, c),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: scheme.outlineVariant,
                                            width: 0.5,
                                          ),
                                          color: _cellColor(
                                            cell,
                                            isSelected,
                                            scheme,
                                          ),
                                        ),
                                        child: Center(
                                          child: _cellText(
                                            cell,
                                            isSelected,
                                            size,
                                            scheme,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildNumberPad(scheme),
                          const SizedBox(height: 8),
                        ],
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

  Color _cellColor(KakuroCell cell, bool isSelected, ColorScheme scheme) {
    switch (cell.type) {
      case KakuroCellType.block:
        return scheme.surfaceContainerHighest;
      case KakuroCellType.clue:
        return scheme.surfaceContainerHighest;
      case KakuroCellType.input:
        if (isSelected) return scheme.primaryContainer;
        if (cell.given) return scheme.surfaceContainerLow;
        if (cell.value > 0) return scheme.tertiaryContainer;
        return scheme.surface;
    }
  }

  Widget _cellText(
    KakuroCell cell,
    bool isSelected,
    double size,
    ColorScheme scheme,
  ) {
    switch (cell.type) {
      case KakuroCellType.block:
        return const SizedBox.shrink();
      case KakuroCellType.clue:
        return FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (cell.colSum > 0)
                  Text(
                    '${cell.colSum}',
                    style: TextStyle(
                      fontSize: size * 0.14,
                      color: scheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (cell.rowSum > 0)
                  Text(
                    '${cell.rowSum}',
                    style: TextStyle(
                      fontSize: size * 0.14,
                      color: scheme.tertiary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        );
      case KakuroCellType.input:
        final text = cell.value > 0 ? '${cell.value}' : '';
        return Text(
          text,
          style: TextStyle(
            fontSize: size * 0.35,
            fontWeight: cell.given ? FontWeight.bold : FontWeight.normal,
            color: cell.given ? scheme.onSurface : scheme.primary,
          ),
        );
    }
  }

  Widget _buildNumberPad(ColorScheme scheme) {
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var n = 1; n <= 9; n++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: SizedBox(
                width: 32,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: scheme.surfaceContainerHighest,
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: () => widget.game.inputNumber(n),
                  child: Text('$n'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
