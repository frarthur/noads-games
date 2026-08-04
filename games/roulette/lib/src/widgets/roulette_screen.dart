import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';
import 'package:wallet_engine/wallet_engine.dart';

import '../roulette_game.dart';
import '../roulette_state.dart';

class RouletteScreen extends StatefulWidget {
  final RouletteGame game;

  const RouletteScreen({super.key, required this.game});

  @override
  State<RouletteScreen> createState() => _RouletteScreenState();
}

class _RouletteScreenState extends State<RouletteScreen> {
  StreamSubscription<GameState>? _subscription;
  late RouletteState _currentState;
    static const _chipValues = [1, 5, 10, 25, 50, 100];
  int _selectedChip = 10;
  bool _showPause = false;
  int _spinningNumber = 0;
  Timer? _spinTimer;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _currentState = RouletteState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      bets: [],
      balance: Wallet.instance.balance,
      isSpinning: false,
      winningNumbers: [],
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        final prevSpinning = _currentState.isSpinning;
        setState(() {
          _currentState = s as RouletteState;
        });
        if (!prevSpinning && _currentState.isSpinning) {
          _startSpinAnimation();
        } else if (prevSpinning && !_currentState.isSpinning) {
          _spinTimer?.cancel();
        }
      }
    });
  }

  void _startSpinAnimation() {
    _spinTimer?.cancel();
    _spinTimer = Timer.periodic(const Duration(milliseconds: 80), (t) {
      if (mounted) setState(() => _spinningNumber = _random.nextInt(37));
    });
  }

  @override void dispose() { _spinTimer?.cancel(); _subscription?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GameScreenWrapper(
      title: 'Roulette',
      scoreWidget: GameScoreDisplay(score: _currentState.balance),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              _buildResultDisplay(colorScheme),
              _buildChipSelector(colorScheme),
              Expanded(child: _buildBettingTable(colorScheme)),
              _buildActionBar(colorScheme),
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

  Widget _buildResultDisplay(ColorScheme colorScheme) {
    if (_currentState.isSpinning) {
      final displayNumber = _spinningNumber;
      final isRedNum = RouletteGame.redNumbers.contains(displayNumber);
      final numColor = displayNumber == 0 ? Colors.green : (isRedNum ? Colors.red : Colors.black);
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: colorScheme.surface, borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(shape: BoxShape.circle, color: numColor, border: Border.all(color: Colors.white, width: 3)),
            child: Center(child: Text('$displayNumber', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22))),
          ),
          const SizedBox(width: 16),
          Text('La roue tourne...', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
        ]),
      );
    }

    if (_currentState.lastResult == null) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          'Placez vos mises',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      );
    }

    final result = _currentState.lastResult!;
    final isRed = RouletteGame.redNumbers.contains(result);
    final color = result == 0
        ? Colors.green
        : (isRed ? Colors.red : Colors.black);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Center(
              child: Text(
                '$result',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          if (_currentState.winAmount != null && _currentState.winAmount! > 0)
            Text(
              '+${_currentState.winAmount}',
              style: TextStyle(
                color: Colors.green,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            )
          else if (_currentState.bets.isNotEmpty)
            Text(
              '-${_currentState.totalBet}',
              style: TextStyle(
                color: Colors.red,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChipSelector(ColorScheme colorScheme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: _chipValues.map((value) {
          final selected = _selectedChip == value;
          final canAfford = _currentState.balance >= value;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: canAfford
                  ? () => setState(() => _selectedChip = value)
                  : null,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? colorScheme.primary
                      : (canAfford
                            ? Colors.grey.shade300
                            : Colors.grey.shade200),
                  border: Border.all(
                    color: selected ? colorScheme.onPrimary : Colors.grey,
                    width: selected ? 3 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    '$value',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: selected
                          ? colorScheme.onPrimary
                          : (canAfford ? Colors.black87 : Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBettingTable(ColorScheme colorScheme) {
    final isRed = RouletteGame.redNumbers.contains;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: _numberCell(0, Colors.green, colorScheme),
              ),
              Expanded(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 12,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: 36,
                  itemBuilder: (context, index) {
                    final num = index + 1;
                    final color = showBetNumbers.contains(num)
                        ? Colors.amber.shade300
                        : (isRed(num) ? Colors.red : Colors.black);
                    return _numberCell(num, color, colorScheme, isSmall: true);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _outsideBetCell('1-18', RouletteBetType.low, colorScheme),
              _outsideBetCell('Pair', RouletteBetType.even, colorScheme),
              _outsideBetCell('🔴', RouletteBetType.red, colorScheme),
              _outsideBetCell('⬛', RouletteBetType.black, colorScheme),
              _outsideBetCell('Impair', RouletteBetType.odd, colorScheme),
              _outsideBetCell('19-36', RouletteBetType.high, colorScheme),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _outsideBetCell('1ère 12', RouletteBetType.dozen1, colorScheme),
              _outsideBetCell('2ème 12', RouletteBetType.dozen2, colorScheme),
              _outsideBetCell('3ème 12', RouletteBetType.dozen3, colorScheme),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _outsideBetCell('Col 1', RouletteBetType.column1, colorScheme),
              _outsideBetCell('Col 2', RouletteBetType.column2, colorScheme),
              _outsideBetCell('Col 3', RouletteBetType.column3, colorScheme),
            ],
          ),
        ],
      ),
    );
  }

  Set<int> get showBetNumbers {
    final numbers = <int>{};
    for (final bet in _currentState.bets) {
      numbers.addAll(bet.numbers);
    }
    return numbers;
  }

  Widget _numberCell(
    int num,
    Color color,
    ColorScheme colorScheme, {
    bool isSmall = false,
  }) {
    return GestureDetector(
      onTap: () {
        widget.game.addBet(
          RouletteBetType.straight,
          _selectedChip,
          numbers: [num],
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Text(
            '$num',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: isSmall ? 10 : 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _outsideBetCell(
    String label,
    RouletteBetType type,
    ColorScheme colorScheme,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          widget.game.addBet(type, _selectedChip);
        },
        child: Container(
          height: 36,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color:
                showBetNumbers.any(
                  (n) => RouletteGame.numbersForType(type).contains(n),
                )
                ? Colors.amber.shade200
                : Colors.green.shade700,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionBar(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          OutlinedButton(
            onPressed:
                _currentState.bets.isNotEmpty && !_currentState.isSpinning
                ? () => widget.game.clearBets()
                : null,
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed:
                _currentState.bets.isNotEmpty && !_currentState.isSpinning
                ? () => widget.game.spin()
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            ),
            child: _currentState.isSpinning
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Lancer', style: TextStyle(fontSize: 18)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Mise : ${_currentState.totalBet}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }


}
