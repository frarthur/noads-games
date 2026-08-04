import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';
import 'package:wallet_engine/wallet_engine.dart';

import '../pinguin_game.dart';
import '../pinguin_state.dart';

class PinguinScreen extends StatefulWidget {
  final PinguinGame game;

  const PinguinScreen({super.key, required this.game});

  @override
  State<PinguinScreen> createState() => _PinguinScreenState();
}

class _PinguinScreenState extends State<PinguinScreen> {
  StreamSubscription<GameState>? _subscription;
  late PinguinState _currentState;
  final ScrollController _scrollController = ScrollController();
  static const double _blockWidth = 52.0;
  bool _showPause = false;

  @override
  void initState() {
    super.initState();
    _currentState = PinguinState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      currentBlock: 0,
      bet: 0,
      balance: Wallet.instance.balance,
      isPlaying: false,
      cashedOut: false,
      multiplier: 1.0,
      crashed: false,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as PinguinState;
        });
        _scrollToCurrentBlock();
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToCurrentBlock() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final target = _currentState.currentBlock * _blockWidth;
        final maxScroll = _scrollController.position.maxScrollExtent;
        _scrollController.animateTo(
          target.clamp(0.0, maxScroll),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final roundEnded = _currentState.crashed || _currentState.cashedOut;
    final showPlaceholder = !_currentState.isPlaying && !roundEnded;

    return GameScreenWrapper(
      title: 'Pinguin',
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
                      _buildGameArea(colorScheme, enabled: _currentState.isPlaying),
                      if (roundEnded)
                        _buildResultBanner(colorScheme),
                      if (showPlaceholder)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Text(
                              'Placez une mise pour commencer',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              _buildBetSection(colorScheme, enabled: !_currentState.isPlaying),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _currentState.cashedOut ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _currentState.cashedOut ? Colors.green : Colors.red,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _currentState.cashedOut ? 'Encaissé !' : 'Le pingouin est tombé !',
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

  Widget _buildGameArea(ColorScheme colorScheme, {bool enabled = true}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Text(
            'Multiplicateur : ×${_currentState.multiplier.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gain potentiel : ${(_currentState.bet * _currentState.multiplier).round()}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          _buildBlockPath(colorScheme),
          const SizedBox(height: 24),
          Text(
            'Bloc ${_currentState.currentBlock}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: enabled ? () => widget.game.advance() : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(
                horizontal: 48,
                vertical: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Avancer', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: enabled ? () => widget.game.cashOut() : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 48,
                vertical: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Encaisser', style: TextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockPath(ColorScheme colorScheme) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: 31,
        itemBuilder: (context, i) {
          final isPast = i < _currentState.currentBlock;
          final isCurrent = i == _currentState.currentBlock;
          final isFuture = i > _currentState.currentBlock;
          final showExplosion = isCurrent && _currentState.crashed;
          final showPenguin = isCurrent && _currentState.isPlaying && !_currentState.crashed;

          return Container(
            width: _blockWidth,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 16),
            decoration: BoxDecoration(
              color: isPast
                  ? Colors.blue.shade200.withValues(alpha: 0.3)
                  : Colors.blue.shade300,
              borderRadius: BorderRadius.circular(4),
              border: isCurrent
                  ? Border.all(color: colorScheme.primary, width: 2)
                  : null,
            ),
            child: Center(
              child: showPenguin
                  ? const Text('🐧', style: TextStyle(fontSize: 22))
                  : showExplosion
                  ? const Text('💥', style: TextStyle(fontSize: 22))
                  : isFuture
                  ? Text(
                      '×${widget.game.computeMultiplierForBlock(i).toStringAsFixed(1)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
