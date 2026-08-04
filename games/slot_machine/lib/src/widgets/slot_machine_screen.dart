import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';
import 'package:wallet_engine/wallet_engine.dart';

import '../slot_machine_game.dart';
import '../slot_machine_state.dart';

class SlotMachineScreen extends StatefulWidget {
  final SlotMachineGame game;

  const SlotMachineScreen({super.key, required this.game});

  @override
  State<SlotMachineScreen> createState() => _SlotMachineScreenState();
}

class _SlotMachineScreenState extends State<SlotMachineScreen> {
  StreamSubscription<GameState>? _subscription;
  late SlotMachineState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = SlotMachineState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      reels: [0, 1, 2],
      bet: 10,
      balance: Wallet.instance.balance,
      isSpinning: false,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as SlotMachineState;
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

    return GameScreenWrapper(
      title: 'Machine à sous',
      scoreWidget: GameScoreDisplay(score: _currentState.balance),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 12),
              Text(
                'Solde : ${_currentState.balance} pièces',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_currentState.resultMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _currentState.resultMessage!.contains('+')
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _currentState.resultMessage!.contains('+')
                            ? Colors.green
                            : Colors.red,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      _currentState.resultMessage!,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _currentState.resultMessage!.contains('+')
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              Expanded(child: _buildReels(colorScheme)),
              _buildBetSelector(colorScheme),
              _buildSpinButton(colorScheme),
              const SizedBox(height: 16),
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

  Widget _buildReels(ColorScheme colorScheme) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amber, width: 3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Container(
              width: 80,
              height: 100,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade400, width: 2),
              ),
              child: Center(
                child: Text(
                  SlotMachineGame.symbols[_currentState.reels[i]],
                  style: const TextStyle(fontSize: 48),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildBetSelector(ColorScheme colorScheme) {
    final bets = [1, 5, 10, 25, 50, 100];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Mise :  ', style: TextStyle(fontSize: 16)),
          ...bets.map((amount) {
            final selected = _currentState.bet == amount;
            final canAfford = _currentState.balance >= amount;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: ChoiceChip(
                label: Text('$amount'),
                selected: selected,
                onSelected: canAfford && !_currentState.isSpinning
                    ? (_) => widget.game.setBet(amount)
                    : null,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSpinButton(ColorScheme colorScheme) {
    return SizedBox(
      height: 56,
      width: 160,
      child: ElevatedButton(
        onPressed:
            !_currentState.isSpinning &&
                _currentState.balance >= _currentState.bet
            ? () => widget.game.spin()
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: _currentState.isSpinning
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              )
            : const Text('Lancer', style: TextStyle(fontSize: 20)),
      ),
    );
  }
}
