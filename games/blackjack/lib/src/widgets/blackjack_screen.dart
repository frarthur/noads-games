import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';
import 'package:wallet_engine/wallet_engine.dart';

import '../blackjack_game.dart';
import '../blackjack_state.dart';

class BlackjackScreen extends StatefulWidget {
  final BlackjackGame game;

  const BlackjackScreen({super.key, required this.game});

  @override
  State<BlackjackScreen> createState() => _BlackjackScreenState();
}

class _BlackjackScreenState extends State<BlackjackScreen> {
  StreamSubscription<GameState>? _subscription;
  late BlackjackState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = BlackjackState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      playerHand: [],
      dealerHand: [],
      bet: 0,
      balance: Wallet.instance.balance,
      phase: BlackjackPhase.betting,
      dealerSecondCardHidden: true,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as BlackjackState;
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

    final isRoundActive = _currentState.phase != BlackjackPhase.roundOver;
    final isBetting = _currentState.phase == BlackjackPhase.betting;

    return GameScreenWrapper(
      title: 'Blackjack',
      scoreWidget: GameScoreDisplay(score: _currentState.balance),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      if (!isBetting)
                        _buildGameArea(colorScheme),
                      _buildResultBanner(colorScheme),
                    ],
                  ),
                ),
              ),
              _buildBetSection(colorScheme, enabled: isBetting),
              _buildActionButtons(colorScheme, enabled: isRoundActive && !isBetting),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton.icon(
                  onPressed: _currentState.phase == BlackjackPhase.roundOver
                      ? () => widget.game.newRound()
                      : null,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Nouvelle main'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
          if (_showPause)
            GamePauseOverlay(
              onResume: () { widget.game.resume(); setState(() => _showPause = false); },
              onRestart: () { widget.game.start(); setState(() => _showPause = false); },
              onQuit: () { widget.game.dispose(); Navigator.of(context).pop(); },
            ),
        ],
      ),
    );
  }

  Widget _buildBetSection(ColorScheme colorScheme, {bool enabled = true}) {
    final bets = [10, 25, 50, 100, 250];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Placez votre mise',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: bets.map((amount) {
              final canAfford = _currentState.balance >= amount;
              return ElevatedButton(
                onPressed: (canAfford && enabled)
                    ? () => widget.game.placeBet(amount)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                child: Text('$amount', style: const TextStyle(fontSize: 16)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResultBanner(ColorScheme colorScheme) {
    if (_currentState.resultMessage == null) return const SizedBox.shrink();
    final isWin = _currentState.resultMessage!.contains('+') ||
        _currentState.resultMessage!.contains('Gag');
    final isPush = _currentState.resultMessage!.contains('Égalit');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: isPush
            ? Colors.orange.shade100
            : (isWin ? Colors.green.shade50 : Colors.red.shade50),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isPush
              ? Colors.orange
              : (isWin ? Colors.green : Colors.red),
          width: 2,
        ),
      ),
      child: Text(
        _currentState.resultMessage!,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isPush
              ? Colors.orange.shade800
              : (isWin ? Colors.green.shade700 : Colors.red.shade700),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildGameArea(ColorScheme colorScheme) {
    return Column(
      children: [
        _buildHand(
          'Croupier',
          _currentState.dealerHand,
          _currentState.dealerSecondCardHidden,
          colorScheme,
          isDealer: true,
        ),
        const Divider(height: 24),
        _buildHand(
          'Votre main',
          _currentState.playerHand,
          false,
          colorScheme,
          isDealer: false,
        ),
        const SizedBox(height: 8),
        Text(
          'Mise : ${_currentState.bet}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }

  Widget _buildHand(
    String label,
    List<BlackjackCard> hand,
    bool hideSecond,
    ColorScheme colorScheme, {
    required bool isDealer,
  }) {
    final score = isDealer && hideSecond
        ? BlackjackState.dealerVisibleScore(hand, true)
        : BlackjackState.handScore(hand);

    return Column(
      children: [
        Text('$label ($score)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: 80,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(hand.length, (i) {
              final hidden = isDealer && hideSecond && i == 1;
              return Card(
                elevation: 2,
                color: hidden ? Colors.grey.shade800 : Colors.white,
                child: SizedBox(
                  width: 48,
                  height: 72,
                  child: Center(
                    child: hidden
                        ? const Icon(Icons.casino, color: Colors.white)
                        : Text(
                            hand[i].display,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: hand[i].suit == '♥' || hand[i].suit == '♦'
                                  ? Colors.red
                                  : Colors.black,
                            ),
                          ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(ColorScheme colorScheme, {bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: enabled ? () => widget.game.hit() : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            child: const Text('Tirer'),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: enabled ? () => widget.game.stand() : null,
            child: const Text('Rester'),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: enabled && _currentState.playerHand.length == 2
                ? () => widget.game.doubleDown()
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade300,
            ),
            child: const Text('Doubler'),
          ),
        ],
      ),
    );
  }
}
