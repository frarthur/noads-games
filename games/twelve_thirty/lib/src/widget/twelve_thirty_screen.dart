import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../twelve_thirty_game.dart';
import '../twelve_thirty_state.dart';

class TwelveThirtyScreen extends StatefulWidget {
  final TwelveThirtyGame game;

  const TwelveThirtyScreen({super.key, required this.game});

  @override
  State<TwelveThirtyScreen> createState() => _TwelveThirtyScreenState();
}

class _TwelveThirtyScreenState extends State<TwelveThirtyScreen> {
  StreamSubscription<GameState>? _subscription;
  late TwelveThirtyState _currentState;
  bool _showPause = false;
  bool get _isRealDice => widget.game.isRealDice;

  @override
  void initState() {
    super.initState();
    _currentState = TwelveThirtyState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      dice: _isRealDice ? List.filled(6, 1) : List.filled(6, 0),
      kept: List.filled(6, false),
      locked: List.filled(6, false),
    );
    _subscription = widget.game.stateStream.listen((state) {
      if (mounted) {
        setState(() {
          _currentState = state as TwelveThirtyState;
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GameScreenWrapper(
      title: '12-30',
      onPause: _currentState.status == GameStatus.playing
          ? () {
              widget.game.pause();
              setState(() => _showPause = true);
            }
          : null,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                _buildHPBars(colorScheme),
                const SizedBox(height: 8),
                if (_currentState.message != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _currentState.message!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const Spacer(),
                _buildDiceGrid(colorScheme, theme),
                const SizedBox(height: 8),
                if (_currentState.isPenaltyPhase && _currentState.isPlayerTurn)
                  Text(
                    'Pénalité — cible : ${_currentState.targetValue}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (_currentState.isPenaltyPhase && _currentState.isPlayerTurn)
                  Text(
                    'Dégâts : ${_currentState.roundScore}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                if (_currentState.isPlayerTurn &&
                    _currentState.kept.where((k) => k).isNotEmpty &&
                    !_currentState.isPenaltyPhase)
                  Text(
                    'Somme gardée : ${_currentState.keptSum}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: _currentState.goalReached
                          ? Colors.green
                          : _currentState.playLow == null &&
                              (_currentState.keptSum <= 12 ||
                               _currentState.keptSum >= 30)
                          ? Colors.green
                          : colorScheme.onSurface,
                      fontWeight: _currentState.goalReached
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                const SizedBox(height: 16),
                _buildActionButtons(theme),
                const SizedBox(height: 16),
              ],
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
          if (_currentState.status == GameStatus.won ||
              _currentState.status == GameStatus.lost)
            GameOverOverlay(
              won: _currentState.status == GameStatus.won,
              score: _currentState.score,
              onRestart: () {
                widget.game.start();
              },
              onQuit: () {
                widget.game.dispose();
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHPBars(ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          child: _buildSingleHPBar(
            label: 'Vous',
            hp: _currentState.playerHP,
            color: Colors.green,
            colorScheme: colorScheme,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSingleHPBar(
            label: 'CPU',
            hp: _currentState.cpuHP,
            color: Colors.red,
            colorScheme: colorScheme,
          ),
        ),
      ],
    );
  }

  Widget _buildSingleHPBar({
    required String label,
    required int hp,
    required Color color,
    required ColorScheme colorScheme,
  }) {
    final double hpPercent = hp / 30.0;
    final Color barColor = hpPercent > 0.5
        ? color
        : hpPercent > 0.25
        ? Colors.orange
        : Colors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: _currentState.isPlayerTurn && label == 'Vous'
                    ? FontWeight.bold
                    : !_currentState.isPlayerTurn && label == 'CPU'
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            Text(
              '$hp/30',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: hpPercent,
            minHeight: 12,
            backgroundColor: colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(barColor),
          ),
        ),
      ],
    );
  }

  Widget _buildDiceGrid(ColorScheme colorScheme, ThemeData theme) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return _buildDieWidget(index, colorScheme, theme);
      },
    );
  }

  Widget _buildDieWidget(int index, ColorScheme colorScheme, ThemeData theme) {
    final value = _currentState.dice[index];
    final isKept = _currentState.kept[index];
    final isLocked = _currentState.locked[index];
    final isInteractive =
        _currentState.status == GameStatus.playing &&
        _currentState.isPlayerTurn &&
        !_currentState.isPenaltyPhase &&
        !isLocked &&
        (_currentState.playLow == null || !_currentState.allDiceKept);

    Color bgColor;
    Color borderColor;
    Color textColor;

    if (isKept) {
      if (_currentState.isPenaltyPhase) {
        bgColor = colorScheme.errorContainer;
        borderColor = colorScheme.error;
        textColor = colorScheme.onErrorContainer;
      } else {
        bgColor = colorScheme.primaryContainer;
        borderColor = colorScheme.primary;
        textColor = colorScheme.onPrimaryContainer;
      }
    } else {
      bgColor = colorScheme.surfaceContainerLow;
      borderColor = colorScheme.outline;
      textColor = colorScheme.onSurface;
    }

    void Function()? onTap;
    if (_isRealDice && isInteractive) {
      if (!isKept) {
        onTap = () => widget.game.setDieValue(index);
      } else {
        onTap = () => widget.game.toggleKeep(index);
      }
    } else {
      onTap = isInteractive ? () => widget.game.toggleKeep(index) : null;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: isKept
              ? [
                  BoxShadow(
                    color: borderColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              _faceForValue(value),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (isLocked)
              Positioned(
                right: 4, bottom: 4,
                child: Icon(Icons.lock, size: 14, color: textColor.withValues(alpha: 0.6)),
              ),
            if (_isRealDice && !isKept && !isLocked)
              Positioned(
                left: 4, top: 4,
                child: Icon(Icons.touch_app, size: 12, color: textColor.withValues(alpha: 0.4)),
              ),
          ],
        ),
      ),
    );
  }

  String _faceForValue(int value) {
    const faces = ['', '⚀', '⚁', '⚂', '⚃', '⚄', '⚅'];
    if (value < 1 || value > 6) return '?';
    return '${faces[value]}\n$value';
  }

  Widget _buildActionButtons(ThemeData theme) {
    if (_currentState.status != GameStatus.playing) {
      return const SizedBox.shrink();
    }

    if (!_currentState.isPlayerTurn) {
      return Text(
        'Le CPU joue...',
        style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 16),
      );
    }

    if (_currentState.isPenaltyPhase) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton.icon(
            onPressed: _currentState.allDiceKept
                ? null
                : widget.game.penaltyRoll,
            icon: const Icon(Icons.casino),
            label: Text(
              _currentState.allDiceKept ? 'Terminé' : 'Lancer (pénalité)',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.errorContainer,
              foregroundColor: theme.colorScheme.onErrorContainer,
            ),
          ),
          if (!_currentState.allDiceKept) ...[
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: widget.game.endTurn,
              child: const Text('Arrêter'),
            ),
          ],
        ],
      );
    }

    final keptCount = _currentState.kept.where((k) => k).length;
    final newKeptCount = _currentState.kept.asMap().entries
        .where((e) => e.value && !_currentState.locked[e.key])
        .length;
    final isFirstRoll = _currentState.dice.every((d) => d == 0);
    final hasUnkept = keptCount < 6;
    final canRoll = (isFirstRoll) || (newKeptCount > 0 && hasUnkept);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (hasUnkept)
          ElevatedButton.icon(
            onPressed: canRoll ? widget.game.rollDice : null,
            icon: const Icon(Icons.casino),
            label: const Text('Relancer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.tertiaryContainer,
              foregroundColor: theme.colorScheme.onTertiaryContainer,
            ),
          ),
        if (hasUnkept) const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: keptCount > 0 ? widget.game.confirmKeep : null,
          icon: const Icon(Icons.check),
          label: Text(
            _currentState.keptSum <= 12 || _currentState.keptSum >= 30
                ? 'Valider (objectif atteint !)'
                : 'Valider',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _currentState.goalReached
                ? Colors.green
                : theme.colorScheme.primaryContainer,
            foregroundColor: _currentState.goalReached
                ? Colors.white
                : theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}
