import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';
import 'package:wallet_engine/wallet_engine.dart';

import '../bomber_game.dart';
import '../bomber_state.dart';

class BomberScreen extends StatefulWidget {
  final BomberGame game;

  const BomberScreen({super.key, required this.game});

  @override
  State<BomberScreen> createState() => _BomberScreenState();
}

class _BomberScreenState extends State<BomberScreen> {
  StreamSubscription<GameState>? _subscription;
  late BomberState _currentState;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = BomberState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      grid: List.generate(5, (_) => List.filled(5, CellState.hidden)),
      gridSize: 5,
      bombCount: 3,
      revealedCount: 0,
      bet: 0,
      multiplier: 1.0,
      balance: Wallet.instance.balance,
      isAlive: true,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as BomberState;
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
    final gameActive = _currentState.isAlive && _currentState.bet > 0;
    final roundEnded = !_currentState.isAlive && _currentState.bet > 0;

    return GameScreenWrapper(
      title: 'Bomber',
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
                      _buildGameArea(colorScheme, enabled: gameActive),
                      if (roundEnded) _buildResultBanner(colorScheme),
                      _buildSetupSection(colorScheme, enabled: !gameActive && !roundEnded),
                    ],
                  ),
                ),
              ),
              _buildBetSection(colorScheme, enabled: !gameActive),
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

  Widget _buildResultBanner(ColorScheme colorScheme) {
    final won = _currentState.winAmount != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: won ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: won ? Colors.green : Colors.red,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            won ? 'Encaissé !' : 'BOUM ! Bombe déclenchée !',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Multiplicateur : ×${_currentState.multiplier.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (_currentState.winAmount != null) ...[
            const SizedBox(height: 4),
            Text(
              '+${_currentState.winAmount} pièces',
              style: const TextStyle(
                color: Colors.green,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGameArea(ColorScheme colorScheme, {bool enabled = true}) {
    final canCashOut = enabled && _currentState.revealedCount > 0;
    return Column(
      children: [
        _buildGrid(colorScheme),
        const SizedBox(height: 8),
        Text(
          'Multiplicateur : ×${_currentState.multiplier.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: canCashOut ? () => widget.game.cashOut() : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 40,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Encaisser (${(_currentState.bet * _currentState.multiplier).round()})',
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildBetSection(ColorScheme colorScheme, {bool enabled = true}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [10, 25, 50, 100, 250].map((amount) {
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

  Widget _buildSetupSection(ColorScheme colorScheme, {bool enabled = true}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (enabled) const SizedBox(height: 16),
        if (enabled)
          Text(
            'Choisissez la difficulté',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        if (enabled) const SizedBox(height: 4),
        if (enabled)
          Text(
            'Bombes : ${_currentState.bombCount} / 24',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        if (enabled) const SizedBox(height: 8),
        if (enabled)
          Slider(
            value: _currentState.bombCount.toDouble(),
            min: 1,
            max: 24,
            divisions: 23,
            label: '${_currentState.bombCount}',
            onChanged: (v) => widget.game.setBombCount(v.round()),
          ),
        if (enabled) const SizedBox(height: 8),
        if (enabled)
          Text(
            'Solde : ${_currentState.balance} pièces',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        if (enabled) const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildGrid(ColorScheme colorScheme) {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _currentState.gridSize,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemCount: _currentState.gridSize * _currentState.gridSize,
        itemBuilder: (context, index) {
          final row = index ~/ _currentState.gridSize;
          final col = index % _currentState.gridSize;
          final cell = _currentState.grid[row][col];

          return GestureDetector(
            onTap: _currentState.isAlive
                ? () => widget.game.revealCell(row, col)
                : null,
            child: Container(
              decoration: BoxDecoration(
                color: _cellColor(cell),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: cell == CellState.hidden
                      ? Colors.grey.shade400
                      : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Center(child: _cellIcon(cell)),
            ),
          );
        },
      ),
    );
  }

  Color _cellColor(CellState cell) {
    switch (cell) {
      case CellState.hidden:
        return Colors.blue.shade600;
      case CellState.safe:
        return Colors.green.shade400;
      case CellState.bomb:
        return Colors.red.shade600;
    }
  }

  Widget _cellIcon(CellState cell) {
    switch (cell) {
      case CellState.hidden:
        return const Icon(Icons.help_outline, color: Colors.white70);
      case CellState.safe:
        return const Icon(Icons.check, color: Colors.white);
      case CellState.bomb:
        return const Text('💣', style: TextStyle(fontSize: 28));
    }
  }
}
