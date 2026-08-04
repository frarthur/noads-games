import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';

import 'pinguin_state.dart';

class PinguinGame extends GameInstance {
  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  int _currentBlock = 0;
  int _bet = 0;
  bool _isPlaying = false;
  bool _cashedOut = false;
  double _multiplier = 1.0;
  bool _crashed = false;
  int? _winAmount;

  static const double _rtp = 0.96;
  static const double _baseProb = 0.97;
  static const int _maxBlocks = 30;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late PinguinState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  @override
  void init() {
    _currentBlock = 0;
    _bet = 0;
    _isPlaying = false;
    _cashedOut = false;
    _multiplier = 1.0;
    _crashed = false;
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

  Future<bool> placeBet(int amount) async {
    if (_isPlaying) return false;
    final result = await Wallet.instance.spend(amount);
    if (result < 0) return false;
    _bet = amount;
    _currentBlock = 0;
    _crashed = false;
    _cashedOut = false;
    _multiplier = 1.0;
    _winAmount = null;
    _isPlaying = true;
    _updateState(GameStatus.playing);
    return true;
  }

  void advance() {
    if (!_isPlaying) return;
    _currentBlock++;
    _calculateMultiplier();

    final prob = (_baseProb - _currentBlock * 0.01).clamp(0.01, 1.0);
    if (_random.nextDouble() > prob) {
      _crashed = true;
      _isPlaying = false;
      _updateState(GameStatus.playing);
    } else if (_currentBlock >= _maxBlocks) {
      _isPlaying = false;
      cashOut();
    } else {
      _updateState(GameStatus.playing);
    }
  }

  double computeMultiplierForBlock(int block) {
    if (block <= 0) return 1.0;
    var cumulative = 1.0;
    for (var i = 1; i <= block; i++) {
      final prob = (_baseProb - i * 0.01).clamp(0.01, 1.0);
      cumulative *= prob;
    }
    cumulative = cumulative.clamp(0.001, 1.0);
    final mult = (_rtp / cumulative).clamp(1.01, 1000.0);
    return double.parse(mult.toStringAsFixed(4));
  }

  void _calculateMultiplier() {
    var cumulative = 1.0;
    for (var i = 1; i <= _currentBlock; i++) {
      final prob = (_baseProb - i * 0.01).clamp(0.01, 1.0);
      cumulative *= prob;
    }
    cumulative = cumulative.clamp(0.001, 1.0);
    _multiplier = (_rtp / cumulative).clamp(1.01, 1000.0);
    _multiplier = double.parse(_multiplier.toStringAsFixed(4));
  }

  Future<void> cashOut() async {
    if (!_isPlaying || _crashed) return;
    _isPlaying = false;
    _cashedOut = true;
    _winAmount = (_bet * _multiplier).round();
    await Wallet.instance.earn(_winAmount!);
    _updateState(GameStatus.playing);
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
    state = PinguinState(
      status: status,
      score: Wallet.instance.balance,
      elapsedTime: _accumulatedTime,
      currentBlock: _currentBlock,
      bet: _bet,
      balance: Wallet.instance.balance,
      isPlaying: _isPlaying,
      cashedOut: _cashedOut,
      multiplier: _multiplier,
      crashed: _crashed,
      winAmount: _winAmount,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'pinguin',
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
