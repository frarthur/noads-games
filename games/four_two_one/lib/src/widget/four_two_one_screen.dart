import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../four_two_one_game.dart';
import '../four_two_one_state.dart';

class FourTwoOneScreen extends StatefulWidget {
  final FourTwoOneGame game;

  const FourTwoOneScreen({super.key, required this.game});

  @override
  State<FourTwoOneScreen> createState() => _FourTwoOneScreenState();
}

class _FourTwoOneScreenState extends State<FourTwoOneScreen> {
  StreamSubscription<GameState>? _subscription;
  late FourTwoOneState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = FourTwoOneState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      diceValues: [0, 0, 0],
      lockedDice: [false, false, false],
      rollsLeft: 3,
      turnsPlayed: 0,
      history: [],
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as FourTwoOneState;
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
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GameScreenWrapper(
      title: '421',
      scoreWidget: _buildScoreWidget(colorScheme),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              if (_currentState.isTwoPlayer)
                _buildPlayerIndicator(colorScheme),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  _currentState.isTwoPlayer
                      ? 'Tour ${_currentState.currentPlayer == 1 ? _currentState.player1Turns + 1 : _currentState.player2Turns + 1}/${_currentState.totalTurns ~/ 2}'
                      : 'Tour ${_currentState.turnsPlayed + 1}/${_currentState.totalTurns}',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                'Lancers restants : ${_currentState.rollsLeft}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              if (_currentState.currentCombination != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _currentState.currentCombination!,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      return _buildDie(i, colorScheme);
                    }),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(
                      width: 120,
                      child: ElevatedButton.icon(
                        onPressed:
                            _currentState.status == GameStatus.playing &&
                                _currentState.rollsLeft > 0 &&
                                _currentState.turnsPlayed <
                                    _currentState.totalTurns
                            ? () => widget.game.rollDice()
                            : null,
                        icon: const Icon(Icons.casino),
                        label: const Text('Lancer'),
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: OutlinedButton.icon(
                        onPressed:
                            _currentState.status == GameStatus.playing &&
                                _currentState.diceValues.every((v) => v > 0)
                            ? () => widget.game.done()
                            : null,
                        icon: const Icon(Icons.check),
                        label: const Text('Terminer'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (_currentState.isTwoPlayer)
                SizedBox(
                  height: 160,
                  child: _buildTwoPlayerHistory(colorScheme),
                )
              else
                SizedBox(
                  height: 150,
                  child: _buildHistory(colorScheme),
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
          if (_currentState.status == GameStatus.won)
            _buildGameOverOverlay(colorScheme),
        ],
      ),
    );
  }

  Widget _buildScoreWidget(ColorScheme colorScheme) {
    if (_currentState.isTwoPlayer) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'J1: ${_currentState.player1Score}',
            style: TextStyle(
              fontWeight:
                  _currentState.currentPlayer == 1
                      ? FontWeight.bold
                      : FontWeight.normal,
              color: _currentState.currentPlayer == 1
                  ? colorScheme.primary
                  : colorScheme.onSurface,
            ),
          ),
          Text(
            'J2: ${_currentState.player2Score}',
            style: TextStyle(
              fontWeight:
                  _currentState.currentPlayer == 2
                      ? FontWeight.bold
                      : FontWeight.normal,
              color: _currentState.currentPlayer == 2
                  ? colorScheme.primary
                  : colorScheme.onSurface,
            ),
          ),
        ],
      );
    }
    return GameScoreDisplay(score: _currentState.score);
  }

  Widget _buildPlayerIndicator(ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _currentState.currentPlayer == 1
            ? colorScheme.primaryContainer.withValues(alpha: 0.5)
            : colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _currentState.currentPlayer == 1
              ? colorScheme.primary
              : colorScheme.secondary,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person,
            color: _currentState.currentPlayer == 1
                ? colorScheme.primary
                : colorScheme.secondary,
          ),
          const SizedBox(width: 8),
          Text(
            'Joueur ${_currentState.currentPlayer}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _currentState.currentPlayer == 1
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDie(int index, ColorScheme colorScheme) {
    final value = _currentState.diceValues[index];
    final locked = _currentState.lockedDice[index];
    final isRealDice = widget.game.isRealDice;
    final canInteract =
        _currentState.status == GameStatus.playing &&
        _currentState.canLock &&
        value > 0 &&
        _currentState.rollsLeft < 3;

    void Function()? onTap;
    if (isRealDice && _currentState.status == GameStatus.playing) {
      onTap = () => widget.game.setDieValue(index);
    } else {
      onTap = canInteract ? () => widget.game.toggleLock(index) : null;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: locked
              ? colorScheme.tertiaryContainer
              : value > 0
              ? colorScheme.surfaceContainerHighest
              : colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: locked ? colorScheme.tertiary : colorScheme.outline,
            width: locked ? 3 : 1.5,
          ),
        ),
        child: value > 0
            ? _buildDiceFace(value, colorScheme)
            : Center(
                child: Text(
                  '?',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface.withAlpha(80),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildDiceFace(int value, ColorScheme colorScheme) {
    return CustomPaint(
      size: const Size(80, 80),
      painter: _DiceFacePainter(value: value, color: colorScheme.onSurface),
    );
  }

  Widget _buildHistory(ColorScheme colorScheme) {
    if (_currentState.history.isEmpty) {
      return Center(
        child: Text(
          'Aucun tour joué',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withAlpha(100),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _currentState.history.length,
      itemBuilder: (context, i) {
        final result = _currentState.history[i];
        final isBest =
            _currentState.status == GameStatus.won &&
            widget.game.getBestCombination().contains(result);
        return ListTile(
          dense: true,
          leading: CircleAvatar(
            radius: 14,
            backgroundColor: isBest
                ? Colors.amber
                : colorScheme.surfaceContainerHighest,
            child: Text(
              '${i + 1}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          title: Text(
            result,
            style: TextStyle(
              fontWeight: isBest ? FontWeight.bold : FontWeight.normal,
              color: isBest ? Colors.amber.shade700 : null,
            ),
          ),
          trailing: isBest
              ? const Icon(Icons.star, color: Colors.amber, size: 20)
              : null,
        );
      },
    );
  }

  Widget _buildTwoPlayerHistory(ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(child: _buildPlayerHistory('J1', _currentState.player1History, colorScheme, false)),
        VerticalDivider(width: 1, color: colorScheme.outline.withValues(alpha: 0.3)),
        Expanded(child: _buildPlayerHistory('J2', _currentState.player2History, colorScheme, true)),
      ],
    );
  }

  Widget _buildPlayerHistory(
    String label,
    List<String> turns,
    ColorScheme colorScheme,
    bool isPlayer2,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isPlayer2 ? colorScheme.secondary : colorScheme.primary,
            ),
          ),
        ),
        Expanded(
          child: turns.isEmpty
              ? Center(
                  child: Text(
                    '-',
                    style: TextStyle(color: colorScheme.onSurface.withAlpha(100)),
                  ),
                )
              : ListView.builder(
                  itemCount: turns.length,
                  itemBuilder: (context, i) {
                    final result = turns[i];
                    return ListTile(
                      dense: true,
                      title: Text(
                        result,
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildGameOverOverlay(ColorScheme colorScheme) {
    String title;
    int displayScore;

    if (_currentState.isTwoPlayer) {
      final best1 = _getBestFromHistory(_currentState.player1History);
      final best2 = _getBestFromHistory(_currentState.player2History);
      final rank1 = _combinationRank(best1);
      final rank2 = _combinationRank(best2);

      if (rank1 < rank2) {
        title = 'Joueur 1 gagne ! ($best1)';
      } else if (rank2 < rank1) {
        title = 'Joueur 2 gagne ! ($best2)';
      } else if (_currentState.player1Score > _currentState.player2Score) {
        title = 'Joueur 1 gagne !';
      } else if (_currentState.player2Score > _currentState.player1Score) {
        title = 'Joueur 2 gagne !';
      } else {
        title = 'Égalité !';
      }
      displayScore = 0;
    } else {
      title = 'Partie terminée';
      displayScore = _currentState.score;
    }

    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events,
                  size: 64,
                  color: Colors.amber,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                if (_currentState.isTwoPlayer) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Joueur 1 : ${_currentState.player1Score} pts',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    'Joueur 2 : ${_currentState.player2Score} pts',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  Text(
                    'Score : $displayScore',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => widget.game.start(),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Rejouer'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    widget.game.dispose();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('Quitter'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getBestFromHistory(List<String> history) {
    if (history.isEmpty) return '';
    var best = history[0];
    var bestRank = _combinationRank(best);
    for (final h in history.skip(1)) {
      final rank = _combinationRank(h);
      if (rank < bestRank) {
        bestRank = rank;
        best = h;
      }
    }
    return best;
  }

  int _combinationRank(String combination) {
    if (combination == '421') return 0;
    if (combination.contains('brelan')) {
      final val = int.parse(combination[0]);
      return 100 - val;
    }
    if (combination.contains('suite')) {
      final val = int.parse(combination[0]);
      return 200 - val;
    }
    final ptsStr = combination.replaceAll(' pts', '');
    final pts = int.tryParse(ptsStr) ?? 0;
    return 300 - pts;
  }
}

class _DiceFacePainter extends CustomPainter {
  final int value;
  final Color color;

  _DiceFacePainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final dotRadius = size.width * 0.09;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final offset = size.width * 0.23;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    void drawDot(double x, double y) {
      canvas.drawCircle(Offset(x, y), dotRadius, paint);
    }

    switch (value) {
      case 1:
        drawDot(cx, cy);
      case 2:
        drawDot(cx - offset, cy - offset);
        drawDot(cx + offset, cy + offset);
      case 3:
        drawDot(cx - offset, cy - offset);
        drawDot(cx, cy);
        drawDot(cx + offset, cy + offset);
      case 4:
        drawDot(cx - offset, cy - offset);
        drawDot(cx + offset, cy - offset);
        drawDot(cx - offset, cy + offset);
        drawDot(cx + offset, cy + offset);
      case 5:
        drawDot(cx - offset, cy - offset);
        drawDot(cx + offset, cy - offset);
        drawDot(cx, cy);
        drawDot(cx - offset, cy + offset);
        drawDot(cx + offset, cy + offset);
      case 6:
        drawDot(cx - offset, cy - offset);
        drawDot(cx + offset, cy - offset);
        drawDot(cx - offset, cy);
        drawDot(cx + offset, cy);
        drawDot(cx - offset, cy + offset);
        drawDot(cx + offset, cy + offset);
    }
  }

  @override
  bool shouldRepaint(covariant _DiceFacePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.color != color;
  }
}
