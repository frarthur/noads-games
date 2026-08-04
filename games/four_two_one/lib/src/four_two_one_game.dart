import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'four_two_one_generator.dart';
import 'four_two_one_state.dart';

class FourTwoOneGame extends GameInstance {
  static const _turnsPerPlayer = 5;
  static const _maxRolls = 3;
  static const _diceCount = 3;

  final FourTwoOneGenerator _generator = FourTwoOneGenerator();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  bool _isTwoPlayer = false;
  bool _isRealDice = false;

  final List<int> _diceValues = List.filled(_diceCount, 0);
  final List<bool> _lockedDice = List.filled(_diceCount, false);
  int _rollsLeft = _maxRolls;
  int _turnsPlayed = 0;
  int _score = 0;
  final List<String> _history = [];
  String? _currentCombination;

  int _currentPlayer = 1;
  int _player1Turns = 0;
  int _player2Turns = 0;
  final List<String> _player1History = [];
  final List<String> _player2History = [];
  int _player1Score = 0;
  int _player2Score = 0;

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  FourTwoOneGame({bool isTwoPlayer = false, bool isRealDice = false}) {
    _isTwoPlayer = isTwoPlayer;
    _isRealDice = isRealDice;
  }

  @override
  late FourTwoOneState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  int get _maxTurns => _isTwoPlayer ? _turnsPerPlayer * 2 : 10;

  bool get isRealDice => _isRealDice;

  void setDieValue(int index) {
    if (!_isRealDice) return;
    if (state.status != GameStatus.playing) return;
    if (index < 0 || index >= _diceCount) return;
    if (_lockedDice[index]) return;

    _diceValues[index] = _diceValues[index] >= 6 ? 1 : _diceValues[index] + 1;
    _rollsLeft = _maxRolls;
    for (var i = 0; i < _diceCount; i++) {
      if (_diceValues[i] <= 0) return;
    }
    _updateState(GameStatus.playing);
  }

  @override
  void init() {
    _resetPlayerData();
    _resetState();
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _resetPlayerData();
    _resetState();
    _accumulatedTime = Duration.zero;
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

  void _resetPlayerData() {
    _currentPlayer = 1;
    _player1Turns = 0;
    _player2Turns = 0;
    _player1History.clear();
    _player2History.clear();
    _player1Score = 0;
    _player2Score = 0;
    _history.clear();
  }

  void _resetState() {
    for (var i = 0; i < _diceCount; i++) {
      _diceValues[i] = 0;
      _lockedDice[i] = false;
    }
    _rollsLeft = _maxRolls;
    _currentCombination = null;
  }

  void rollDice() {
    if (state.status != GameStatus.playing) return;
    if (_rollsLeft <= 0) return;
    if (_turnsPlayed >= _maxTurns) return;

    final newValues = _generator.rollDice(_diceValues, _lockedDice);
    for (var i = 0; i < _diceCount; i++) {
      if (!_lockedDice[i]) {
        _diceValues[i] = newValues[i];
      }
    }
    _rollsLeft--;

    if (_rollsLeft == 0) {
      for (var i = 0; i < _diceCount; i++) {
        _lockedDice[i] = false;
      }
    }

    _updateState(GameStatus.playing);
  }

  void toggleLock(int index) {
    if (state.status != GameStatus.playing) return;
    if (index < 0 || index >= _diceCount) return;
    if (_diceValues[index] <= 0) return;
    if (!state.canLock) return;

    _lockedDice[index] = !_lockedDice[index];
    if (state.lockedCount >= _diceCount - 1) {
      _lockedDice[index] = false;
    }

    _updateState(GameStatus.playing);
  }

  void done() {
    if (state.status != GameStatus.playing) return;
    if (_turnsPlayed >= _maxTurns) return;

    final allRolled = _diceValues.every((v) => v > 0);
    if (!allRolled) return;

    final combination = evaluateCombination();
    _currentCombination = combination;
    _history.add(combination);

    if (_currentPlayer == 1) {
      _player1History.add(combination);
      _player1Score += _diceValues.fold(0, (a, b) => a + b);
      _player1Turns++;
    } else {
      _player2History.add(combination);
      _player2Score += _diceValues.fold(0, (a, b) => a + b);
      _player2Turns++;
    }

    _score += _diceValues.fold(0, (a, b) => a + b);
    _turnsPlayed++;

    if (_turnsPlayed >= _maxTurns) {
      _tickElapsed();
      _updateState(GameStatus.won);
      return;
    }

    if (_isTwoPlayer) {
      if (_turnsPlayed == _turnsPerPlayer) {
        _currentPlayer = 2;
      }
    }

    _resetState();
    _updateState(GameStatus.playing);
  }

  String evaluateCombination() {
    final sorted = List<int>.from(_diceValues)..sort((a, b) => b.compareTo(a));

    if (sorted[0] == 4 && sorted[1] == 2 && sorted[2] == 1) {
      return '421';
    }

    if (sorted[0] == sorted[1] && sorted[1] == sorted[2]) {
      return '${sorted[0]}${sorted[1]}${sorted[2]} brelan';
    }

    if (sorted[0] == 6 && sorted[1] == 5 && sorted[2] == 4) {
      return '654 suite';
    }
    if (sorted[0] == 5 && sorted[1] == 4 && sorted[2] == 3) {
      return '543 suite';
    }
    if (sorted[0] == 4 && sorted[1] == 3 && sorted[2] == 2) {
      return '432 suite';
    }
    if (sorted[0] == 3 && sorted[1] == 2 && sorted[2] == 1) {
      return '321 suite';
    }

    final total = sorted.fold(0, (a, b) => a + b);
    return '$total pts';
  }

  List<String> getBestCombination() {
    if (_history.isEmpty) return [];

    final ranked = _history.map((h) => _combinationRank(h)).toList();
    var bestIndex = 0;
    for (var i = 1; i < ranked.length; i++) {
      if (ranked[i] < ranked[bestIndex]) {
        bestIndex = i;
      }
    }
    return [_history[bestIndex]];
  }

  int _combinationRank(String combination) {
    if (combination == '421') return 0;

    if (combination.contains('brelan')) {
      final val = int.parse(combination[0]);
      return 100 - val;
    }

    if (combination.contains('suite')) {
      final val = int.parse(combination[0]);
      return 200 - val;
    }

    final ptsStr = combination.replaceAll(' pts', '');
    final pts = int.tryParse(ptsStr) ?? 0;
    return 300 - pts;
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
    state = FourTwoOneState(
      status: status,
      score: _score,
      elapsedTime: _accumulatedTime,
      diceValues: List<int>.from(_diceValues),
      lockedDice: List<bool>.from(_lockedDice),
      rollsLeft: _rollsLeft,
      turnsPlayed: _turnsPlayed,
      history: List<String>.from(_history),
      currentCombination: _currentCombination,
      isTwoPlayer: _isTwoPlayer,
      currentPlayer: _currentPlayer,
      player1Turns: _player1Turns,
      player2Turns: _player2Turns,
      player1History: List<String>.from(_player1History),
      player2History: List<String>.from(_player2History),
      player1Score: _player1Score,
      player2Score: _player2Score,
      totalTurns: _maxTurns,
      isRealDice: _isRealDice,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: '421',
      version: 2,
      savedAt: DateTime.now(),
      data: {
        'diceValues': _diceValues,
        'lockedDice': _lockedDice,
        'rollsLeft': _rollsLeft,
        'turnsPlayed': _turnsPlayed,
        'score': _score,
        'history': _history,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'isTwoPlayer': _isTwoPlayer,
        'currentPlayer': _currentPlayer,
        'player1Turns': _player1Turns,
        'player2Turns': _player2Turns,
        'player1History': _player1History,
        'player2History': _player2History,
        'player1Score': _player1Score,
        'player2Score': _player2Score,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    final loadedValues = (json['diceValues'] as List).cast<int>();
    final loadedLocked = (json['lockedDice'] as List).cast<bool>();
    for (var i = 0; i < _diceCount; i++) {
      _diceValues[i] = loadedValues[i];
      _lockedDice[i] = loadedLocked[i];
    }
    _rollsLeft = json['rollsLeft'] as int;
    _turnsPlayed = json['turnsPlayed'] as int;
    _score = json['score'] as int;
    _history.clear();
    _history.addAll((json['history'] as List).cast<String>());
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);

    _isTwoPlayer = json['isTwoPlayer'] as bool? ?? false;
    _currentPlayer = json['currentPlayer'] as int? ?? 1;
    _player1Turns = json['player1Turns'] as int? ?? 0;
    _player2Turns = json['player2Turns'] as int? ?? 0;
    _player1History.clear();
    if (json['player1History'] != null) {
      _player1History.addAll((json['player1History'] as List).cast<String>());
    }
    _player2History.clear();
    if (json['player2History'] != null) {
      _player2History.addAll((json['player2History'] as List).cast<String>());
    }
    _player1Score = json['player1Score'] as int? ?? 0;
    _player2Score = json['player2Score'] as int? ?? 0;

    _updateState(GameStatus.idle);
  }
}
