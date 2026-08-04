import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'dominoes_state.dart';

class DominoesGame extends GameInstance {
  List<(int, int)> _playerHand = [];
  List<(int, int)> _aiHand = [];
  List<(int, int)> _boardTiles = [];
  List<(int, int)> _boneyard = [];
  int _leftEnd = -1;
  int _rightEnd = -1;
  int _currentPlayer = 1;
  int _wins = 0;
  int _losses = 0;
  bool _botThinking = false;
  bool _firstMove = true;

  final _random = Random();

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late DominoesState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  List<(int, int)> _createBoneyard() {
    final tiles = <(int, int)>[];
    for (var i = 0; i <= 6; i++) {
      for (var j = i; j <= 6; j++) {
        tiles.add((i, j));
      }
    }
    tiles.shuffle(_random);
    return tiles;
  }

  int _handScore(List<(int, int)> hand) {
    return hand.fold(0, (sum, t) => sum + t.$1 + t.$2);
  }

  bool canPlay((int, int) tile) {
    if (_firstMove) return true;
    return tile.$1 == _leftEnd ||
        tile.$1 == _rightEnd ||
        tile.$2 == _leftEnd ||
        tile.$2 == _rightEnd;
  }

  (int, int) _orientedTile((int, int) tile, {required bool onRight}) {
    final matchEnd = onRight ? _rightEnd : _leftEnd;
    if (tile.$1 == matchEnd) {
      return (tile.$1, tile.$2);
    }
    return (tile.$2, tile.$1);
  }

  void _playTile(List<(int, int)> hand, int index, {bool onRight = true}) {
    final tile = hand[index];
    hand.removeAt(index);
    if (_firstMove) {
      _leftEnd = tile.$1;
      _rightEnd = tile.$2;
      _boardTiles.add(tile);
      _firstMove = false;
      return;
    }

    final oriented = _orientedTile(tile, onRight: onRight);
    if (onRight) {
      _rightEnd = oriented.$2;
      _boardTiles.add(oriented);
    } else {
      _leftEnd = oriented.$1;
      _boardTiles.insert(0, oriented);
    }
  }

  int _bestAiPlay() {
    var best = -1;
    var bestScore = -1;
    for (var i = 0; i < _aiHand.length; i++) {
      if (!canPlay(_aiHand[i])) continue;
      final score = _aiHand[i].$1 + _aiHand[i].$2;
      if (score > bestScore) {
        bestScore = score;
        best = i;
      }
    }
    return best;
  }

  bool _shouldPlayOnRight((int, int) tile) {
    if (tile.$1 == _rightEnd || tile.$2 == _rightEnd) return true;
    return false;
  }

  void _drawForPlayer() {
    if (_boneyard.isEmpty) return;
    _playerHand.add(_boneyard.removeAt(0));
  }

  void _drawForAi() {
    if (_boneyard.isEmpty) return;
    _aiHand.add(_boneyard.removeAt(0));
  }

  @override
  void init() {
    _playerHand = [];
    _aiHand = [];
    _boardTiles = [];
    _boneyard = [];
    _leftEnd = -1;
    _rightEnd = -1;
    _currentPlayer = 1;
    _wins = 0;
    _losses = 0;
    _botThinking = false;
    _firstMove = true;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _boneyard = _createBoneyard();
    _playerHand = [];
    _aiHand = [];
    _boardTiles = [];
    for (var i = 0; i < 7; i++) {
      if (_boneyard.isNotEmpty) _playerHand.add(_boneyard.removeAt(0));
      if (_boneyard.isNotEmpty) _aiHand.add(_boneyard.removeAt(0));
    }
    _leftEnd = -1;
    _rightEnd = -1;
    _currentPlayer = 1;
    _botThinking = false;
    _firstMove = true;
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

  void _endGameCheck() {
    if (_playerHand.isEmpty) {
      _wins++;
      _tickElapsed();
      _updateState(GameStatus.won);
    } else if (_aiHand.isEmpty) {
      _losses++;
      _tickElapsed();
      _updateState(GameStatus.lost);
    } else if (_boneyard.isEmpty) {
      final canPlayPlayer = _playerHand.any((t) => canPlay(t));
      final canPlayAi = _aiHand.any((t) => canPlay(t));
      if (!canPlayPlayer && !canPlayAi) {
        final playerScore = _handScore(_playerHand);
        final aiScore = _handScore(_aiHand);
        if (playerScore < aiScore) {
          _wins++;
          _updateState(GameStatus.won);
        } else if (aiScore < playerScore) {
          _losses++;
          _updateState(GameStatus.lost);
        } else {
          _updateState(GameStatus.won);
        }
      }
    }
  }

  void playTile(int index) {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_botThinking) return;
    if (index < 0 || index >= _playerHand.length) return;
    if (!canPlay(_playerHand[index])) return;

    final tile = _playerHand[index];
    final onRight = _firstMove || _shouldPlayOnRight(tile);
    _playTile(_playerHand, index, onRight: onRight);
    _currentPlayer = 2;

    if (_playerHand.isEmpty) {
      _wins++;
      _tickElapsed();
      _updateState(GameStatus.won);
      return;
    }

    _updateState(GameStatus.playing);
    _doAiTurn();
  }

  void drawTile() {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_botThinking) return;
    if (_boneyard.isEmpty) {
      _currentPlayer = 2;
      _updateState(GameStatus.playing);
      _doAiTurn();
      return;
    }
    _drawForPlayer();
    final playerCanPlay = _playerHand.any((t) => canPlay(t));
    if (!playerCanPlay && _boneyard.isEmpty) {
      _currentPlayer = 2;
      _updateState(GameStatus.playing);
      _doAiTurn();
    } else {
      _updateState(GameStatus.playing);
    }
  }

  Future<void> _doAiTurn() async {
    _botThinking = true;
    await Future.delayed(const Duration(milliseconds: 500));

    var aiPlayIndex = _bestAiPlay();
    while (aiPlayIndex < 0 && _boneyard.isNotEmpty) {
      _drawForAi();
      aiPlayIndex = _bestAiPlay();
    }

    if (aiPlayIndex >= 0) {
      final tile = _aiHand[aiPlayIndex];
      final onRight = _firstMove || _shouldPlayOnRight(tile);
      _playTile(_aiHand, aiPlayIndex, onRight: onRight);
    }
    _botThinking = false;

    if (_aiHand.isEmpty) {
      _losses++;
      _tickElapsed();
      _updateState(GameStatus.lost);
      return;
    }

    _currentPlayer = 1;

    _endGameCheck();
    if (state.status != GameStatus.playing) return;

    final playerCanPlay2 = _playerHand.any((t) => canPlay(t));
    if (!playerCanPlay2 && _boneyard.isEmpty) {
      _endGameCheck();
      return;
    }

    _updateState(GameStatus.playing);
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  int _calculateScore() {
    return _wins * 40;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = DominoesState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      playerHand: List<(int, int)>.from(_playerHand),
      aiHand: List<(int, int)>.from(_aiHand),
      boardTiles: List<(int, int)>.from(_boardTiles),
      leftEnd: _leftEnd,
      rightEnd: _rightEnd,
      boneyardCount: _boneyard.length,
      currentPlayer: _currentPlayer,
      playerCount: _playerHand.length,
      aiCount: _aiHand.length,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'dominoes',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'playerHand': _playerHand.map((t) => [t.$1, t.$2]).toList(),
        'aiHand': _aiHand.map((t) => [t.$1, t.$2]).toList(),
        'boardTiles': _boardTiles.map((t) => [t.$1, t.$2]).toList(),
        'boneyard': _boneyard.map((t) => [t.$1, t.$2]).toList(),
        'leftEnd': _leftEnd,
        'rightEnd': _rightEnd,
        'currentPlayer': _currentPlayer,
        'wins': _wins,
        'losses': _losses,
        'firstMove': _firstMove,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _playerHand = (json['playerHand'] as List)
        .map((t) => (t[0] as int, t[1] as int))
        .toList();
    _aiHand = (json['aiHand'] as List)
        .map((t) => (t[0] as int, t[1] as int))
        .toList();
    _boardTiles = (json['boardTiles'] as List)
        .map((t) => (t[0] as int, t[1] as int))
        .toList();
    _boneyard = (json['boneyard'] as List)
        .map((t) => (t[0] as int, t[1] as int))
        .toList();
    _leftEnd = json['leftEnd'] as int;
    _rightEnd = json['rightEnd'] as int;
    _currentPlayer = json['currentPlayer'] as int;
    _wins = json['wins'] as int;
    _losses = json['losses'] as int;
    _firstMove = json['firstMove'] as bool;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
