import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';

import 'bomber_state.dart';

class BomberGame extends GameInstance {
  final Random _random = Random();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  static const int _gridSize = 5;
  late List<List<CellState>> _grid;
  final Set<int> _bombPositions = {};
  int _bombCount = 3;
  int _revealedCount = 0;
  int _bet = 0;
  double _multiplier = 1.0;
  bool _isAlive = true;
  int? _winAmount;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late BomberState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initGrid() {
    _grid = List.generate(
      _gridSize,
      (_) => List.filled(_gridSize, CellState.hidden),
    );

    _bombPositions.clear();
    final positions = <int>[];
    for (var i = 0; i < _gridSize * _gridSize; i++) {
      positions.add(i);
    }
    positions.shuffle(_random);
    _bombPositions.addAll(positions.take(_bombCount));
  }

  @override
  void init() {
    _grid = List.generate(
      _gridSize,
      (_) => List.filled(_gridSize, CellState.hidden),
    );
    _bombPositions.clear();
    _bombCount = 3;
    _revealedCount = 0;
    _bet = 0;
    _multiplier = 1.0;
    _isAlive = true;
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

  void setBombCount(int count) {
    if (_isAlive && _bet == 0) {
      _bombCount = count.clamp(1, 24);
      _updateState(GameStatus.playing);
    }
  }

  Future<bool> placeBet(int amount) async {
    if (_bet > 0 && _isAlive) return false;
    final result = await Wallet.instance.spend(amount);
    if (result < 0) return false;
    _bet = amount;
    _initGrid();
    _revealedCount = 0;
    _multiplier = 1.0;
    _isAlive = true;
    _winAmount = null;
    _updateState(GameStatus.playing);
    return true;
  }

  void revealCell(int row, int col) {
    if (!_isAlive) return;
    if (row < 0 || row >= _gridSize || col < 0 || col >= _gridSize) return;
    if (_grid[row][col] != CellState.hidden) return;

    final index = row * _gridSize + col;
    if (_bombPositions.contains(index)) {
      _grid[row][col] = CellState.bomb;
      _isAlive = false;
      _updateState(GameStatus.playing);
    } else {
      _grid[row][col] = CellState.safe;
      _revealedCount++;
      _multiplier = _calculateMultiplier();
      _updateState(GameStatus.playing);

      final safeCells = _gridSize * _gridSize - _bombCount;
      if (_revealedCount >= safeCells) {
        _isAlive = false;
        _winAmount = (_bet * _multiplier).round();
        Wallet.instance.earn(_winAmount!);
        _updateState(GameStatus.playing);
      }
    }
  }

  Future<void> cashOut() async {
    if (!_isAlive || _bet == 0 || _revealedCount == 0) return;
    _isAlive = false;
    _winAmount = (_bet * _multiplier).round();
    await Wallet.instance.earn(_winAmount!);
    _revealAll();
    _updateState(GameStatus.playing);
  }

  void _revealAll() {
    for (var r = 0; r < _gridSize; r++) {
      for (var c = 0; c < _gridSize; c++) {
        if (_grid[r][c] == CellState.hidden) {
          final index = r * _gridSize + c;
          _grid[r][c] =
              _bombPositions.contains(index) ? CellState.bomb : CellState.safe;
        }
      }
    }
  }

  double _calculateMultiplier() {
    var m = 1.0;
    for (var i = 0; i < _revealedCount; i++) {
      m += 0.2 + i * 0.05;
    }
    return double.parse(m.toStringAsFixed(2));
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
    state = BomberState(
      status: status,
      score: Wallet.instance.balance,
      elapsedTime: _accumulatedTime,
      grid: _grid.map((row) => List<CellState>.from(row)).toList(),
      gridSize: _gridSize,
      bombCount: _bombCount,
      revealedCount: _revealedCount,
      bet: _bet,
      multiplier: _multiplier,
      balance: Wallet.instance.balance,
      isAlive: _isAlive,
      winAmount: _winAmount,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'bomber',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'grid': _grid.map((row) => row.map((c) => c.index).toList()).toList(),
        'bombPositions': _bombPositions.toList(),
        'bombCount': _bombCount,
        'revealedCount': _revealedCount,
        'bet': _bet,
        'multiplier': _multiplier,
        'isAlive': _isAlive,
        'balance': Wallet.instance.balance,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _grid = (json['grid'] as List)
        .map(
          (row) =>
              (row as List).map((c) => CellState.values[c as int]).toList(),
        )
        .toList();
    _bombPositions
      ..clear()
      ..addAll((json['bombPositions'] as List).cast<int>());
    _bombCount = json['bombCount'] as int;
    _revealedCount = json['revealedCount'] as int;
    _bet = json['bet'] as int;
    _multiplier = (json['multiplier'] as num).toDouble();
    _isAlive = json['isAlive'] as bool;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
