import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'battleship_state.dart';

class BattleshipGame extends GameInstance {
  final int boardSize;
  late List<int> _ships;
  List<List<int>> _playerBoard = [];
  List<List<int>> _enemyBoard = [];
  List<List<bool>> _playerHits = [];
  List<List<bool>> _enemyHits = [];
  BattleshipPhase _phase = BattleshipPhase.placement;
  int _placingIndex = 0;
  bool _placingHorizontal = true;
  int _wins = 0;
  int _hits = 0;
  int _misses = 0;
  bool _botThinking = false;

  final _random = Random();

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  BattleshipGame({required this.boardSize}) {
    if (boardSize == 7) {
      _ships = [3, 2, 2];
    } else {
      _ships = [5, 4, 3, 3, 2];
    }
  }

  @override
  late BattleshipState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  List<List<int>> _emptyBoard() =>
      List.generate(boardSize, (_) => List.filled(boardSize, 0));

  List<List<bool>> _emptyHits() =>
      List.generate(boardSize, (_) => List.filled(boardSize, false));

  bool _canPlace(
    List<List<int>> board,
    int row,
    int col,
    int size,
    bool horizontal,
  ) {
    for (var i = 0; i < size; i++) {
      final r = horizontal ? row : row + i;
      final c = horizontal ? col + i : col;
      if (r >= boardSize || c >= boardSize) return false;
      if (board[r][c] != 0) return false;
      for (var dr = -1; dr <= 1; dr++) {
        for (var dc = -1; dc <= 1; dc++) {
          final nr = r + dr;
          final nc = c + dc;
          if (nr >= 0 && nr < boardSize && nc >= 0 && nc < boardSize) {
            if (board[nr][nc] != 0) return false;
          }
        }
      }
    }
    return true;
  }

  void _placeOnBoard(
    List<List<int>> board,
    int row,
    int col,
    int size,
    bool horizontal,
  ) {
    for (var i = 0; i < size; i++) {
      final r = horizontal ? row : row + i;
      final c = horizontal ? col + i : col;
      board[r][c] = 1;
    }
  }

  void _aiPlaceShips() {
    final board = _emptyBoard();
    for (final size in _ships) {
      var placed = false;
      while (!placed) {
        final row = _random.nextInt(boardSize);
        final col = _random.nextInt(boardSize);
        final horizontal = _random.nextBool();
        if (_canPlace(board, row, col, size, horizontal)) {
          _placeOnBoard(board, row, col, size, horizontal);
          placed = true;
        }
      }
    }
    _enemyBoard = board;
    _enemyHits = _emptyHits();
  }

  bool _allSunk(List<List<bool>> hits, List<List<int>> board) {
    for (var r = 0; r < boardSize; r++) {
      for (var c = 0; c < boardSize; c++) {
        if (board[r][c] == 1 && !hits[r][c]) return false;
      }
    }
    return true;
  }

  (int, int)? _aiTarget(List<List<bool>> hits, List<List<int>> board) {
    final candidates = <(int, int)>[];
    for (var r = 0; r < boardSize; r++) {
      for (var c = 0; c < boardSize; c++) {
        if (hits[r][c] && board[r][c] == 1) {
          for (final d in [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
            final nr = r + d.$1;
            final nc = c + d.$2;
            if (nr >= 0 &&
                nr < boardSize &&
                nc >= 0 &&
                nc < boardSize &&
                !hits[nr][nc]) {
              candidates.add((nr, nc));
            }
          }
        }
      }
    }
    if (candidates.isNotEmpty) {
      return candidates[_random.nextInt(candidates.length)];
    }

    final parity = <(int, int)>[];
    for (var r = 0; r < boardSize; r++) {
      for (var c = 0; c < boardSize; c++) {
        if (!hits[r][c] && (r + c) % 2 == 0) parity.add((r, c));
      }
    }
    if (parity.isNotEmpty) return parity[_random.nextInt(parity.length)];

    for (var r = 0; r < boardSize; r++) {
      for (var c = 0; c < boardSize; c++) {
        if (!hits[r][c]) return (r, c);
      }
    }
    return null;
  }

  @override
  void init() {
    _playerBoard = _emptyBoard();
    _enemyBoard = _emptyBoard();
    _playerHits = _emptyHits();
    _enemyHits = _emptyHits();
    _phase = BattleshipPhase.placement;
    _placingIndex = 0;
    _placingHorizontal = true;
    _wins = 0;
    _hits = 0;
    _misses = 0;
    _botThinking = false;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _playerBoard = _emptyBoard();
    _playerHits = _emptyHits();
    _phase = BattleshipPhase.placement;
    _placingIndex = 0;
    _placingHorizontal = true;
    _hits = 0;
    _misses = 0;
    _botThinking = false;
    _accumulatedTime = Duration.zero;
    _startTime = DateTime.now();
    _aiPlaceShips();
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

  void toggleShipOrientation() {
    if (_phase != BattleshipPhase.placement) return;
    _placingHorizontal = !_placingHorizontal;
    _updateState(GameStatus.playing);
  }

  void placeShip(int row, int col) {
    if (_phase != BattleshipPhase.placement) return;
    if (_placingIndex >= _ships.length) return;
    final size = _ships[_placingIndex];
    if (!_canPlace(_playerBoard, row, col, size, _placingHorizontal)) return;
    _placeOnBoard(_playerBoard, row, col, size, _placingHorizontal);
    _placingIndex++;
    if (_placingIndex >= _ships.length) {
      _phase = BattleshipPhase.battle;
    }
    _updateState(GameStatus.playing);
  }

  Future<void> fireAtEnemy(int row, int col) async {
    if (_phase != BattleshipPhase.battle) return;
    if (_botThinking) return;
    if (_enemyHits[row][col]) return;
    _enemyHits[row][col] = true;
    final isHit = _enemyBoard[row][col] == 1;
    if (isHit) _hits++;
    _updateState(GameStatus.playing);

    if (_allSunk(_enemyHits, _enemyBoard)) {
      _wins++;
      _phase = BattleshipPhase.gameover;
      _tickElapsed();
      _updateState(GameStatus.won);
      return;
    }

    if (isHit) return;

    _botThinking = true;
    _updateState(GameStatus.playing);
    await Future.delayed(const Duration(milliseconds: 500));
    if (state.status != GameStatus.playing) {
      _botThinking = false;
      return;
    }

    final target = _aiTarget(_playerHits, _playerBoard);
    if (target != null) {
      _playerHits[target.$1][target.$2] = true;
      if (_playerBoard[target.$1][target.$2] == 1) _misses++;
    }
    _botThinking = false;

    if (_allSunk(_playerHits, _playerBoard)) {
      _phase = BattleshipPhase.gameover;
      _tickElapsed();
      _updateState(GameStatus.lost);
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
    return _wins * 50 + _hits * 10;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = BattleshipState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      playerBoard: _playerBoard.map((r) => List<int>.from(r)).toList(),
      enemyBoard: _enemyBoard.map((r) => List<int>.from(r)).toList(),
      playerHits: _playerHits.map((r) => List<bool>.from(r)).toList(),
      enemyHits: _enemyHits.map((r) => List<bool>.from(r)).toList(),
      phase: _phase,
      boardSize: boardSize,
      placingIndex: _placingIndex,
      placingHorizontal: _placingHorizontal,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'battleship',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'playerBoard': _playerBoard,
        'enemyBoard': _enemyBoard,
        'playerHits': _playerHits.map((r) => r.toList()).toList(),
        'enemyHits': _enemyHits.map((r) => r.toList()).toList(),
        'phase': _phase.index,
        'placingIndex': _placingIndex,
        'wins': _wins,
        'hits': _hits,
        'misses': _misses,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'boardSize': boardSize,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _playerBoard = (json['playerBoard'] as List)
        .map((r) => List<int>.from(r))
        .toList();
    _enemyBoard = (json['enemyBoard'] as List)
        .map((r) => List<int>.from(r))
        .toList();
    _playerHits = (json['playerHits'] as List)
        .map((r) => List<bool>.from(r))
        .toList();
    _enemyHits = (json['enemyHits'] as List)
        .map((r) => List<bool>.from(r))
        .toList();
    _phase = BattleshipPhase.values[json['phase'] as int];
    _placingIndex = json['placingIndex'] as int;
    _wins = json['wins'] as int;
    _hits = json['hits'] as int;
    _misses = json['misses'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
