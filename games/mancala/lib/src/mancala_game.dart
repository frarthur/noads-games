import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'mancala_state.dart';

class MancalaGame extends GameInstance {
  static const int pitsPerSide = 6;
  static const int initialStones = 4;

  List<int> _pits = [];
  int _storePlayer = 0;
  int _storeAi = 0;
  int _currentPlayer = 1;
  int _wins = 0;
  int _losses = 0;
  bool _botThinking = false;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late MancalaState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initBoard() {
    _pits = List.filled(pitsPerSide * 2, initialStones);
    _storePlayer = 0;
    _storeAi = 0;
  }

  bool _isPlayerSide(int pit) => pit < pitsPerSide;
  bool _isAiSide(int pit) => pit >= pitsPerSide;
  int _oppositePit(int pit) => pitsPerSide * 2 - 1 - pit;

  (List<int>, int, int, bool) _simulateMove(
    List<int> pits,
    int storePlayer,
    int storeAi,
    int pit,
  ) {
    final newPits = List<int>.from(pits);
    final stones = newPits[pit];
    newPits[pit] = 0;

    var pos = pit;
    var extraTurn = false;
    var curStore = storePlayer;
    var oppStore = storeAi;
    final isPlayer = _isPlayerSide(pit);

    for (var s = 0; s < stones; s++) {
      pos = (pos + 1) % (pitsPerSide * 2);
      if (isPlayer && pos == pitsPerSide) {
        curStore++;
        if (s == stones - 1) extraTurn = true;
        pos = (pos + 1) % (pitsPerSide * 2);
      } else if (!isPlayer && pos == pitsPerSide * 2 - 1) {
        oppStore++;
        if (s == stones - 1) extraTurn = true;
        pos = (pos + 1) % (pitsPerSide * 2);
      }
      newPits[pos]++;
    }

    if (newPits[pos] == 1) {
      if (isPlayer && _isPlayerSide(pos) && newPits[_oppositePit(pos)] > 0) {
        curStore += newPits[_oppositePit(pos)] + 1;
        newPits[_oppositePit(pos)] = 0;
        newPits[pos] = 0;
      } else if (!isPlayer &&
          _isAiSide(pos) &&
          newPits[_oppositePit(pos)] > 0) {
        oppStore += newPits[_oppositePit(pos)] + 1;
        newPits[_oppositePit(pos)] = 0;
        newPits[pos] = 0;
      }
    }

    return (newPits, curStore, oppStore, extraTurn);
  }

  int _eval(List<int> pits, int storePlayer, int storeAi) {
    return storePlayer - storeAi;
  }

  int _minimax(
    List<int> pits,
    int storePlayer,
    int storeAi,
    int player,
    int depth,
  ) {
    if (depth == 0) return _eval(pits, storePlayer, storeAi);

    if (player == 1) {
      var best = -10000;
      for (var i = 0; i < pitsPerSide; i++) {
        if (pits[i] == 0) continue;
        final (np, sp, sa, extra) = _simulateMove(
          pits,
          storePlayer,
          storeAi,
          i,
        );
        final nextPlayer = extra ? 1 : 2;
        final val = _minimax(np, sp, sa, nextPlayer, depth - 1);
        if (val > best) best = val;
      }
      if (best == -10000) return _eval(pits, storePlayer, storeAi);
      return best;
    } else {
      var best = 10000;
      for (var i = pitsPerSide; i < pitsPerSide * 2; i++) {
        if (pits[i] == 0) continue;
        final (np, sp, sa, extra) = _simulateMove(
          pits,
          storePlayer,
          storeAi,
          i,
        );
        final nextPlayer = extra ? 2 : 1;
        final val = _minimax(np, sp, sa, nextPlayer, depth - 1);
        if (val < best) best = val;
      }
      if (best == 10000) return _eval(pits, storePlayer, storeAi);
      return best;
    }
  }

  int _bestAiMove() {
    var best = -1;
    var bestScore = -10000;
    for (var i = pitsPerSide; i < pitsPerSide * 2; i++) {
      if (_pits[i] == 0) continue;
      final (np, sp, sa, extra) = _simulateMove(
        _pits,
        _storePlayer,
        _storeAi,
        i,
      );
      final nextPlayer = extra ? 2 : 1;
      final score = _minimax(np, sp, sa, nextPlayer, 5);
      if (score < bestScore) {
        bestScore = score;
        best = i;
      }
    }
    return best;
  }

  bool _isGameOver(List<int> pits) {
    final playerSide = pits.sublist(0, pitsPerSide).every((p) => p == 0);
    final aiSide = pits.sublist(pitsPerSide).every((p) => p == 0);
    return playerSide || aiSide;
  }

  void _collectRemaining() {
    for (var i = 0; i < pitsPerSide; i++) {
      _storeAi += _pits[i + pitsPerSide];
      _pits[i + pitsPerSide] = 0;
    }
    for (var i = 0; i < pitsPerSide; i++) {
      _storePlayer += _pits[i];
      _pits[i] = 0;
    }
  }

  @override
  void init() {
    _initBoard();
    _currentPlayer = 1;
    _wins = 0;
    _losses = 0;
    _botThinking = false;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _initBoard();
    _currentPlayer = 1;
    _botThinking = false;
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

  Future<void> pickPit(int pit) async {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_botThinking) return;
    if (pit < 0 || pit >= pitsPerSide) return;
    if (_pits[pit] == 0) return;

    final (np, sp, sa, extra) = _simulateMove(
      _pits,
      _storePlayer,
      _storeAi,
      pit,
    );
    _pits = np;
    _storePlayer = sp;
    _storeAi = sa;

    if (_isGameOver(_pits)) {
      _collectRemaining();
      _tickElapsed();
      if (_storePlayer > _storeAi) {
        _wins++;
        _updateState(GameStatus.won);
      } else if (_storeAi > _storePlayer) {
        _losses++;
        _updateState(GameStatus.lost);
      } else {
        _updateState(GameStatus.won);
      }
      return;
    }

    if (extra) {
      _updateState(GameStatus.playing);
      return;
    }

    _currentPlayer = 2;
    _botThinking = true;
    _updateState(GameStatus.playing);
    await Future.delayed(const Duration(milliseconds: 300));

    while (_currentPlayer == 2) {
      final aiPit = _bestAiMove();
      if (aiPit < 0) break;
      final (anp, asp, aap, aextra) = _simulateMove(
        _pits,
        _storePlayer,
        _storeAi,
        aiPit,
      );
      _pits = anp;
      _storePlayer = asp;
      _storeAi = aap;

      if (_isGameOver(_pits)) {
        _collectRemaining();
        _botThinking = false;
        _tickElapsed();
        if (_storePlayer > _storeAi) {
          _wins++;
          _updateState(GameStatus.won);
        } else if (_storeAi > _storePlayer) {
          _losses++;
          _updateState(GameStatus.lost);
        } else {
          _updateState(GameStatus.won);
        }
        return;
      }

      if (!aextra) break;
    }

    _botThinking = false;
    _currentPlayer = 1;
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
    return _wins * 30 + _storePlayer;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = MancalaState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      pits: List<int>.from(_pits),
      storePlayer: _storePlayer,
      storeAi: _storeAi,
      currentPlayer: _currentPlayer,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'mancala',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'pits': _pits,
        'storePlayer': _storePlayer,
        'storeAi': _storeAi,
        'currentPlayer': _currentPlayer,
        'wins': _wins,
        'losses': _losses,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _pits = List<int>.from(json['pits'] as List);
    _storePlayer = json['storePlayer'] as int;
    _storeAi = json['storeAi'] as int;
    _currentPlayer = json['currentPlayer'] as int;
    _wins = json['wins'] as int;
    _losses = json['losses'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
