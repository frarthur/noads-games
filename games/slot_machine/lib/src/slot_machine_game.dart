import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';

import 'slot_machine_state.dart';

class SlotMachineGame extends GameInstance {
  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  List<int> _reels = [0, 1, 2];
  int _bet = 10;
  bool _isSpinning = false;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  static const symbols = ['🍒', '🍋', '🍊', '🍇', '💎'];

  static const _multipliers = [
    2,
    3,
    5,
    10,
    20,
  ]; // cherry, lemon, orange, grape, diamond

  @override
  late SlotMachineState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  @override
  void init() {
    _reels = [0, 1, 2];
    _bet = 10;
    _isSpinning = false;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    init();
    _startTime = DateTime.now();
    _updateState(GameStatus.playing);
  }

  @override
  void pause() {
    _tickElapsed();
    _pauseTime = DateTime.now();
    _updateState(GameStatus.paused);
  }

  @override
  void resume() {
    if (_pauseTime != null && _startTime != null) {
      _startTime = _startTime!.add(DateTime.now().difference(_pauseTime!));
    }
    _updateState(GameStatus.playing);
  }

  @override
  void dispose() {
    _stateController.close();
  }

  void setBet(int amount) {
    if (_isSpinning) return;
    if (amount < 1) return;
    _bet = amount;
    _updateState(GameStatus.playing);
  }

  Future<void> spin() async {
    if (_isSpinning) return;
    if (Wallet.instance.balance < _bet) return;

    final spendResult = await Wallet.instance.spend(_bet);
    if (spendResult < 0) return;

    _isSpinning = true;
    _updateState(GameStatus.playing);

    final targetReels = [
      _random.nextInt(symbols.length),
      _random.nextInt(symbols.length),
      _random.nextInt(symbols.length),
    ];

    for (var tick = 0; tick < 10; tick++) {
      _reels = [
        _random.nextInt(symbols.length),
        _random.nextInt(symbols.length),
        _random.nextInt(symbols.length),
      ];
      _updateState(GameStatus.playing);
      await Future.delayed(const Duration(milliseconds: 100));
    }

    _reels = targetReels;
    _isSpinning = false;

    final winnings = _calculateWinnings();
    if (winnings > 0) {
      await Wallet.instance.earn(winnings);
    }
    _updateState(GameStatus.playing);
  }

  int _calculateWinnings() {
    if (_reels[0] == _reels[1] && _reels[1] == _reels[2]) {
      return _bet * _multipliers[_reels[0]];
    }
    if (_reels[0] == _reels[1] ||
        _reels[1] == _reels[2] ||
        _reels[0] == _reels[2]) {
      return (_bet * 1.5).round();
    }
    return 0;
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  String? _resultMessage(int winnings) {
    if (winnings <= 0) return 'Perdu ! -$_bet';
    if (_reels[0] == _reels[1] && _reels[1] == _reels[2]) {
      return '${symbols[_reels[0]]}${symbols[_reels[0]]}${symbols[_reels[0]]} ! +$winnings';
    }
    return 'Gagné ! +$winnings';
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    final winnings = _calculateWinnings();
    state = SlotMachineState(
      status: status,
      score: Wallet.instance.balance,
      elapsedTime: _accumulatedTime,
      reels: List.from(_reels),
      bet: _bet,
      balance: Wallet.instance.balance,
      isSpinning: _isSpinning,
      resultMessage: !_isSpinning ? _resultMessage(winnings) : null,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'slot_machine',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'bet': _bet,
        'balance': Wallet.instance.balance,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _bet = json['bet'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
