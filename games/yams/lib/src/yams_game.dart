import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'yams_generator.dart';
import 'yams_state.dart';

class YamsGame extends GameInstance {
  static const diceCount = 5;
  static const maxRolls = 3;
  static const upperBonusThreshold = 63;
  static const upperBonus = 35;
  static const yahtzeeScore = 50;
  static const fullHouseScore = 25;
  static const smallStraightScore = 15;
  static const largeStraightScore = 30;

  static const upperCategories = [
    'ones',
    'twos',
    'threes',
    'fours',
    'fives',
    'sixes',
  ];

  static const lowerCategories = [
    'threeOfAKind',
    'fourOfAKind',
    'fullHouse',
    'smallStraight',
    'largeStraight',
    'yahtzee',
    'chance',
  ];

  static const allCategories = [...upperCategories, ...lowerCategories];

  late YamsState _state;
  final DiceGenerator _generator = DiceGenerator();
  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  bool _isTwoPlayer = false;
  bool _isRealDice = false;

  Map<String, int?> _player1Scores = {};
  Map<String, int?> _player2Scores = {};
  int _player1Bonus = 0;
  int _player2Bonus = 0;
  int _player1Total = 0;
  int _player2Total = 0;
  int _currentPlayer = 1;
  List<String> _playerNames = ['Joueur 1'];
  List<Map<String, int?>> _allPlayerScores = [{}];

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  YamsGame({bool isTwoPlayer = false, bool isRealDice = false})
    : _isTwoPlayer = isTwoPlayer,
      _isRealDice = isRealDice;

  @override
  YamsState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  Map<String, int?> _emptyScores() => {for (var c in allCategories) c: null};

  List<int> _emptyDice() => List.filled(diceCount, -1);

  List<bool> _emptyLocks() => List.filled(diceCount, false);

  bool get isRealDice => _isRealDice;

  Map<String, int?> get _currentScores =>
      _currentPlayer == 1 ? _player1Scores : _player2Scores;

  set _currentScores(Map<String, int?> value) {
    if (_currentPlayer == 1) {
      _player1Scores = value;
    } else {
      _player2Scores = value;
    }
  }

  int get _currentBonus =>
      _currentPlayer == 1 ? _player1Bonus : _player2Bonus;

  set _currentBonus(int value) {
    if (_currentPlayer == 1) {
      _player1Bonus = value;
    } else {
      _player2Bonus = value;
    }
  }

  int get _currentTotal =>
      _currentPlayer == 1 ? _player1Total : _player2Total;

  set _currentTotal(int value) {
    if (_currentPlayer == 1) {
      _player1Total = value;
    } else {
      _player2Total = value;
    }
  }

  @override
  void init() {
    _accumulatedTime = Duration.zero;
    _player1Scores = _emptyScores();
    _player2Scores = _isTwoPlayer ? _emptyScores() : {};
    _player1Bonus = 0;
    _player2Bonus = 0;
    _player1Total = 0;
    _player2Total = 0;
    _currentPlayer = 1;
    _state = _buildState(GameStatus.idle, _emptyDice(), _emptyLocks(), maxRolls);
    _emit();
  }

  @override
  void start() {
    _accumulatedTime = Duration.zero;
    _player1Scores = _emptyScores();
    _player2Scores = _isTwoPlayer ? _emptyScores() : {};
    _player1Bonus = 0;
    _player2Bonus = 0;
    _player1Total = 0;
    _player2Total = 0;
    _currentPlayer = 1;
    if (_isRealDice) {
      _playerNames = ['Joueur 1'];
      _allPlayerScores = [{}];
      _updateStateRealDice();
    } else {
      _state = _buildState(GameStatus.playing, _emptyDice(), _emptyLocks(), maxRolls);
    }
    _startTime = DateTime.now();
    _emit();
  }

  @override
  void pause() {
    _pauseTime = DateTime.now();
    _state = _buildState(GameStatus.paused, _state.diceValues, _state.lockedDice, _state.rollsLeft);
    _emit();
  }

  @override
  void resume() {
    if (_pauseTime != null && _startTime != null) {
      _startTime = _startTime!.add(DateTime.now().difference(_pauseTime!));
    }
    _state = _buildState(GameStatus.playing, _state.diceValues, _state.lockedDice, _state.rollsLeft);
    _emit();
  }

  @override
  void dispose() {
    _stateController.close();
  }

  bool get _canRoll =>
      _state.status == GameStatus.playing && _state.rollsLeft > 0;

  bool get _diceRolled => !_state.diceValues.contains(-1);

  void rollDice() {
    if (!_canRoll) return;

    final newValues = List<int>.from(_state.diceValues);
    final newLocks = List<bool>.from(_state.lockedDice);

    for (var i = 0; i < diceCount; i++) {
      if (!newLocks[i]) {
        newValues[i] = _generator.roll();
      }
    }

    final newRollsLeft = _state.rollsLeft - 1;
    _state = _buildState(GameStatus.playing, newValues, newLocks, newRollsLeft);
    _updateElapsedTime();
    _emit();
  }

  void toggleLock(int index) {
    if (_state.status != GameStatus.playing) return;
    if (index < 0 || index >= diceCount) return;
    if (_state.diceValues[index] == -1) return;

    final newLocks = List<bool>.from(_state.lockedDice);
    newLocks[index] = !newLocks[index];
    _state = _buildState(GameStatus.playing, _state.diceValues, newLocks, _state.rollsLeft);
    _emit();
  }

  void selectCategory(String category) {
    if (_state.status != GameStatus.playing) return;
    if (!_diceRolled) return;
    if (_currentScores[category] != null) return;

    final score = _calculateCategoryScore(category, _state.diceValues);
    final newScores = Map<String, int?>.from(_currentScores);
    newScores[category] = score;

    _currentScores = newScores;
    _currentBonus = _computeBonus(newScores);
    _currentTotal = _computeTotal(newScores, _currentBonus);

    GameStatus newStatus;
    if (_isTwoPlayer) {
      final p1Filled = _player1Scores.values.every((s) => s != null);
      final p2Filled = _player2Scores.values.every((s) => s != null);
      if (p1Filled && p2Filled) {
        newStatus = GameStatus.won;
      } else {
        _currentPlayer = _currentPlayer == 1 ? 2 : 1;
        newStatus = GameStatus.playing;
      }
    } else {
      final allFilled = newScores.values.every((s) => s != null);
      newStatus = allFilled ? GameStatus.won : GameStatus.playing;
    }

    _state = _buildState(newStatus, _emptyDice(), _emptyLocks(), maxRolls);
    _updateElapsedTime();
    _emit();
  }

  void setCategoryScore(String category, int score) {
    if (_state.status != GameStatus.playing) return;
    if (_currentScores[category] != null) return;

    final newScores = Map<String, int?>.from(_currentScores);
    newScores[category] = score;

    _currentScores = newScores;
    _currentBonus = _computeBonus(newScores);
    _currentTotal = _computeTotal(newScores, _currentBonus);

    GameStatus newStatus;
    if (_isTwoPlayer) {
      final p1Filled = _player1Scores.values.every((s) => s != null);
      final p2Filled = _player2Scores.values.every((s) => s != null);
      if (p1Filled && p2Filled) {
        newStatus = GameStatus.won;
      } else {
        _currentPlayer = _currentPlayer == 1 ? 2 : 1;
        newStatus = GameStatus.playing;
      }
    } else {
      final allFilled = newScores.values.every((s) => s != null);
      newStatus = allFilled ? GameStatus.won : GameStatus.playing;
    }

    _state = _buildState(newStatus, _emptyDice(), _emptyLocks(), maxRolls);
    _updateElapsedTime();
    _emit();
  }

  void clearCategoryScore(String category) {
    if (_state.status != GameStatus.playing) return;
    if (_currentScores[category] == null) return;

    final newScores = Map<String, int?>.from(_currentScores);
    newScores[category] = null;

    _currentScores = newScores;
    _currentBonus = _computeBonus(newScores);
    _currentTotal = _computeTotal(newScores, _currentBonus);

    _state = _buildState(GameStatus.playing, _emptyDice(), _emptyLocks(), maxRolls);
    _updateElapsedTime();
    _emit();
  }
  int _computeBonus(Map<String, int?> scores) {
    var upperSum = 0;
    for (final cat in upperCategories) {
      upperSum += scores[cat] ?? 0;
    }
    return upperSum >= upperBonusThreshold ? upperBonus : 0;
  }

  int _computeTotal(Map<String, int?> scores, int bonus) {
    var total = bonus;
    for (final score in scores.values) {
      total += score ?? 0;
    }
    return total;
  }

  static int calculateCategoryScore(String category, List<int> dice) {
    final counts = <int, int>{};
    for (final d in dice) {
      if (d == -1) return 0;
      counts[d] = (counts[d] ?? 0) + 1;
    }

    switch (category) {
      case 'ones':
        return _sumOfValue(dice, 1);
      case 'twos':
        return _sumOfValue(dice, 2);
      case 'threes':
        return _sumOfValue(dice, 3);
      case 'fours':
        return _sumOfValue(dice, 4);
      case 'fives':
        return _sumOfValue(dice, 5);
      case 'sixes':
        return _sumOfValue(dice, 6);
      case 'threeOfAKind':
        return counts.values.any((c) => c >= 3) ? _sumAll(dice) : 0;
      case 'fourOfAKind':
        return counts.values.any((c) => c >= 4) ? _sumAll(dice) : 0;
      case 'fullHouse':
        return counts.values.contains(3) && counts.values.contains(2)
            ? fullHouseScore
            : 0;
      case 'smallStraight':
        return _hasSmallStraight(dice) ? smallStraightScore : 0;
      case 'largeStraight':
        return _hasLargeStraight(dice) ? largeStraightScore : 0;
      case 'yahtzee':
        return counts.values.contains(5) ? yahtzeeScore : 0;
      case 'chance':
        return _sumAll(dice);
      default:
        return 0;
    }
  }

  int _calculateCategoryScore(String category, List<int> dice) {
    return calculateCategoryScore(category, dice);
  }

  static int _sumOfValue(List<int> dice, int value) {
    return dice.where((d) => d == value).fold(0, (a, b) => a + b);
  }

  static int _sumAll(List<int> dice) {
    return dice.fold(0, (a, b) => a + b);
  }

  static bool _hasSmallStraight(List<int> dice) {
    final sorted = dice.toSet().toList()..sort();
    const sequences = [
      [1, 2, 3, 4],
      [2, 3, 4, 5],
      [3, 4, 5, 6],
    ];
    for (final seq in sequences) {
      if (seq.every((v) => sorted.contains(v))) return true;
    }
    return false;
  }

  static bool _hasLargeStraight(List<int> dice) {
    final sorted = dice.toSet().toList()..sort();
    const sequences = [
      [1, 2, 3, 4, 5],
      [2, 3, 4, 5, 6],
    ];
    for (final seq in sequences) {
      if (seq.every((v) => sorted.contains(v))) return true;
    }
    return false;
  }

  Map<String, int> computePotentialScores() {
    final result = <String, int>{};
    if (!_diceRolled) return result;
    for (final cat in allCategories) {
      if (_currentScores[cat] == null) {
        result[cat] = _calculateCategoryScore(cat, _state.diceValues);
      }
    }
    return result;
  }

  void _updateElapsedTime() {
    final now = DateTime.now();
    final elapsed = _startTime != null
        ? _accumulatedTime + now.difference(_startTime!)
        : _accumulatedTime;
    _state = _state.copyWith(elapsedTime: elapsed);
  }

  YamsState _buildState(
    GameStatus status,
    List<int> diceValues,
    List<bool> lockedDice,
    int rollsLeft,
  ) {
    return YamsState(
      status: status,
      score: _currentTotal,
      elapsedTime: _accumulatedTime,
      diceValues: diceValues,
      lockedDice: lockedDice,
      rollsLeft: rollsLeft,
      scores: Map<String, int?>.from(_currentScores),
      bonus: _currentBonus,
      totalScore: _currentTotal,
      isTwoPlayer: _isTwoPlayer,
      currentPlayer: _currentPlayer,
      player1Scores: Map<String, int?>.from(_player1Scores),
      player2Scores: Map<String, int?>.from(_player2Scores),
      player1Total: _player1Total,
      player2Total: _player2Total,
      player1Bonus: _player1Bonus,
      player2Bonus: _player2Bonus,
      isRealDice: _isRealDice,
      playerNames: List<String>.from(_playerNames),
      allPlayerScores: _allPlayerScores.map((m) => Map<String, int?>.from(m)).toList(),
    );
  }

  void addPlayer(String name) {
    _playerNames.add(name);
    _allPlayerScores.add({});
    _updateStateRealDice();
    _emit();
  }

  void removePlayer(int index) {
    if (_playerNames.length <= 1) return;
    if (index < 0 || index >= _playerNames.length) return;
    _playerNames.removeAt(index);
    _allPlayerScores.removeAt(index);
    _updateStateRealDice();
    _emit();
  }

  void setPlayerScore(int playerIndex, String category, int? score) {
    if (playerIndex < 0 || playerIndex >= _allPlayerScores.length) return;
    _allPlayerScores[playerIndex][category] = score;
    _updateStateRealDice();
    _emit();
  }

  int getPlayerTotal(int playerIndex) {
    if (playerIndex < 0 || playerIndex >= _allPlayerScores.length) return 0;
    final scores = _allPlayerScores[playerIndex];
    var sum = 0;
    for (final cat in upperCategories) {
      if (scores[cat] != null) sum += scores[cat]!;
    }
    if (sum >= 63) sum += 35;
    for (final cat in lowerCategories) {
      if (scores[cat] != null) sum += scores[cat]!;
    }
    return sum;
  }

  void _updateStateRealDice() {
    _state = YamsState.buildRealDice(
      status: GameStatus.playing,
      elapsedTime: _accumulatedTime,
      playerNames: List<String>.from(_playerNames),
      allPlayerScores: _allPlayerScores.map((m) => Map<String, int?>.from(m)).toList(),
    );
  }

  void _emit() {
    _stateController.add(_state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'yams',
      version: 2,
      savedAt: DateTime.now(),
      data: {
        'status': _state.status.name,
        'score': _state.score,
        'elapsedMs': _state.elapsedTime.inMilliseconds,
        'diceValues': _state.diceValues,
        'lockedDice': _state.lockedDice,
        'rollsLeft': _state.rollsLeft,
        'scores': _state.scores,
        'bonus': _state.bonus,
        'totalScore': _state.totalScore,
        'isTwoPlayer': _isTwoPlayer,
        'isRealDice': _isRealDice,
        'currentPlayer': _currentPlayer,
        'player1Scores': _player1Scores,
        'player2Scores': _player2Scores,
        'player1Bonus': _player1Bonus,
        'player2Bonus': _player2Bonus,
        'player1Total': _player1Total,
        'player2Total': _player2Total,
        'playerNames': _playerNames,
        'allPlayerScores': _allPlayerScores
            .map((m) => Map<String, dynamic>.from(m.map((k, v) => MapEntry(k, v))))
            .toList(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    final statusStr = json['status'] as String;
    _isTwoPlayer = json['isTwoPlayer'] as bool? ?? false;
    _isRealDice = json['isRealDice'] as bool? ?? false;
    _currentPlayer = json['currentPlayer'] as int? ?? 1;
    _player1Scores = _readScoreMap(json['player1Scores']);
    _player2Scores = _readScoreMap(json['player2Scores']);
    _player1Bonus = json['player1Bonus'] as int? ?? 0;
    _player2Bonus = json['player2Bonus'] as int? ?? 0;
    _player1Total = json['player1Total'] as int? ?? 0;
    _player2Total = json['player2Total'] as int? ?? 0;
    _playerNames = (json['playerNames'] as List?)?.cast<String>() ?? ['Joueur 1'];
    _allPlayerScores = (json['allPlayerScores'] as List?)
        ?.map((m) => Map<String, int?>.from((m as Map).map((k, v) => MapEntry(k.toString(), v as int?))))
        .toList() ?? [{}];
    _state = YamsState(
      status: GameStatus.values.firstWhere((s) => s.name == statusStr),
      score: json['score'] as int,
      elapsedTime: Duration(milliseconds: json['elapsedMs'] as int),
      diceValues: List<int>.from(json['diceValues'] as List),
      lockedDice: List<bool>.from(json['lockedDice'] as List),
      rollsLeft: json['rollsLeft'] as int,
      scores: _readScoreMap(json['scores']),
      bonus: json['bonus'] as int,
      totalScore: json['totalScore'] as int,
      isTwoPlayer: _isTwoPlayer,
      currentPlayer: _currentPlayer,
      player1Scores: Map<String, int?>.from(_player1Scores),
      player2Scores: Map<String, int?>.from(_player2Scores),
      player1Total: _player1Total,
      player2Total: _player2Total,
      player1Bonus: _player1Bonus,
      player2Bonus: _player2Bonus,
      isRealDice: _isRealDice,
    );
    if (_isRealDice) {
      _updateStateRealDice();
    }
    _emit();
  }

  Map<String, int?> _readScoreMap(dynamic raw) {
    final result = _isTwoPlayer ? _emptyScores() : <String, int?>{for (var c in allCategories) c: null};
    if (raw is Map) {
      for (final entry in raw.entries) {
        result[entry.key.toString()] = entry.value as int?;
      }
    }
    return result;
  }
}
