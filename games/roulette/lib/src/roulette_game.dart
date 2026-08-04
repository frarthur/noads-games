import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';
import 'package:sound_engine/sound_engine.dart';

import 'roulette_state.dart';

class RouletteGame extends GameInstance {
  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  final List<RouletteBet> _bets = [];
  int? _lastResult;
  bool _isSpinning = false;
  int? _winAmount;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  static const redNumbers = {
    1,
    3,
    5,
    7,
    9,
    12,
    14,
    16,
    18,
    19,
    21,
    23,
    25,
    27,
    30,
    32,
    34,
    36,
  };

  @override
  late RouletteState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  @override
  void init() {
    _bets.clear();
    _lastResult = null;
    _isSpinning = false;
    _winAmount = null;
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

  bool canAffordBet(int amount) => Wallet.instance.balance >= amount;

  Future<void> addBet(
    RouletteBetType type,
    int amount, {
    List<int>? numbers,
  }) async {
    if (_isSpinning) return;
    final currentTotal = _bets.fold(0, (sum, b) => sum + b.amount);
    if (Wallet.instance.balance < currentTotal + amount) return;
    final nums = numbers ?? RouletteGame.numbersForType(type);
    if (nums.isEmpty) return;
    _bets.add(RouletteBet(type: type, amount: amount, numbers: nums));
    SoundManager.instance.chip();
    _updateState(GameStatus.playing);
  }

  Future<void> clearBets() async {
    _bets.clear();
    _lastResult = null;
    _winAmount = null;
    _updateState(GameStatus.playing);
  }

  Future<void> spin() async {
    if (_bets.isEmpty) return;
    if (_isSpinning) return;

    final totalBet = _bets.fold(0, (sum, b) => sum + b.amount);
    if (Wallet.instance.balance < totalBet) return;
    await Wallet.instance.spend(totalBet);

    _isSpinning = true;
    SoundManager.instance.spin();
    _updateState(GameStatus.playing);

    final result = _random.nextInt(37);
    _lastResult = result;

    _winAmount = 0;
    final winningNumbers = <int>[];
    for (final bet in _bets) {
      if (bet.numbers.contains(result)) {
        final payout = _payoutForType(bet.type);
        final winForBet = bet.amount * payout;
        _winAmount = _winAmount! + winForBet;
        winningNumbers.addAll(bet.numbers);
      }
    }

    await Future.delayed(const Duration(milliseconds: 1500));
    _isSpinning = false;

    if (_winAmount! > 0) {
      SoundManager.instance.winSound();
      await Wallet.instance.earn(_winAmount!);
    }

    _updateState(GameStatus.playing);
  }

  void placeBetOnTable(RouletteBetType type, int amount, {List<int>? numbers}) {
    if (_isSpinning) return;
    final nums = numbers ?? RouletteGame.numbersForType(type);
    if (nums.isEmpty) return;
    _bets.add(RouletteBet(type: type, amount: amount, numbers: nums));
  }

  static List<int> numbersForType(
    RouletteBetType type, [
    List<int> context = const [],
  ]) {
    switch (type) {
      case RouletteBetType.red:
        return redNumbers.toList();
      case RouletteBetType.black:
        return List.generate(
          36,
          (i) => i + 1,
        ).where((n) => !redNumbers.contains(n)).toList();
      case RouletteBetType.odd:
        return List.generate(18, (i) => i * 2 + 1);
      case RouletteBetType.even:
        return List.generate(18, (i) => i * 2 + 2);
      case RouletteBetType.low:
        return List.generate(18, (i) => i + 1);
      case RouletteBetType.high:
        return List.generate(18, (i) => i + 19);
      case RouletteBetType.dozen1:
        return List.generate(12, (i) => i + 1);
      case RouletteBetType.dozen2:
        return List.generate(12, (i) => i + 13);
      case RouletteBetType.dozen3:
        return List.generate(12, (i) => i + 25);
      case RouletteBetType.column1:
        return List.generate(12, (i) => i * 3 + 1);
      case RouletteBetType.column2:
        return List.generate(12, (i) => i * 3 + 2);
      case RouletteBetType.column3:
        return List.generate(12, (i) => i * 3 + 3);
      case RouletteBetType.straight:
        return context.length == 1 ? context : [];
      case RouletteBetType.split:
        return context;
      case RouletteBetType.street:
        return context;
      case RouletteBetType.corner:
        return context;
    }
  }

  int _payoutForType(RouletteBetType type) {
    switch (type) {
      case RouletteBetType.straight: return 36;
      case RouletteBetType.split: return 18;
      case RouletteBetType.street: return 12;
      case RouletteBetType.corner: return 9;
      default: return 2;
    }
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = RouletteState(
      status: status,
      score: Wallet.instance.balance,
      elapsedTime: _accumulatedTime,
      bets: List.from(_bets),
      balance: Wallet.instance.balance,
      lastResult: _lastResult,
      isSpinning: _isSpinning,
      winAmount: _winAmount,
      winningNumbers: _winAmount != null && _winAmount! > 0
          ? _bets
                .where((b) => b.numbers.contains(_lastResult))
                .expand((b) => b.numbers)
                .toSet()
                .toList()
          : [],
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'roulette',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'balance': Wallet.instance.balance,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
