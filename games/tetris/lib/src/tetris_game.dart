import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:game_engine/game_engine.dart';
import 'package:sound_engine/sound_engine.dart';

import 'tetris_state.dart';
import 'tetromino.dart';

class TetrisGame extends GameInstance {
  static const int cols = 10;
  static const int rows = 20;

  late TetrisState _state;
  List<List<Color?>> _board = [];
  Tetromino? _currentTetromino;
  int _currentX = 0;
  int _currentY = 0;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  Timer? _tickTimer;
  final Random _random = Random();
  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;
  int _level = 1;
  int _totalLines = 0;
  Tetromino? _heldTetromino;
  bool _canHold = true;
  final bool _superMode;

  TetrisGame({bool superMode = false}) : _superMode = superMode;

  @override
  TetrisState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initBoard() {
    _board = List.generate(rows, (_) => List.filled(cols, null));
  }

  int get _tickMs => switch (_level) {
    1 => 800,
    2 => 700,
    3 => 600,
    4 => 500,
    5 => 400,
    6 => 350,
    7 => 300,
    8 => 250,
    9 => 200,
    _ => 150,
  };

  @override
  void init() {
    _initBoard();
    _level = 1;
    _totalLines = 0;
    _accumulatedTime = Duration.zero;
    _state = TetrisState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: _board,
      level: _level,
    );
    _emit();
  }

  @override
  void start() {
    _initBoard();
    _level = 1;
    _totalLines = 0;
    _accumulatedTime = Duration.zero;
    _state = TetrisState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      board: _board,
      level: _level,
    );
    _spawnPiece();
    _state = _state.copyWith(status: GameStatus.playing, score: 0, level: 1);
    _startTime = DateTime.now();
    _emit();
    _startTick();
  }

  @override
  void pause() {
    _tickTimer?.cancel();
    _pauseTime = DateTime.now();
    _state = _state.copyWith(status: GameStatus.paused);
    _emit();
  }

  @override
  void resume() {
    if (_pauseTime != null && _startTime != null) {
      _startTime = _startTime!.add(DateTime.now().difference(_pauseTime!));
    }
    _state = _state.copyWith(status: GameStatus.playing);
    _emit();
    _startTick();
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _stateController.close();
  }

  void _spawnPiece() {
    _currentTetromino = Tetromino.all[_random.nextInt(Tetromino.all.length)];
    _currentX = (cols - _currentTetromino!.shape[0].length) ~/ 2;
    _currentY = 0;

    if (_collides(_currentTetromino!.shape, _currentX, _currentY)) {
      _state = _state.copyWith(status: GameStatus.lost);
      _tickTimer?.cancel();
      _emit();
    }
  }

  bool _collides(List<List<int>> shape, int px, int py) {
    for (var y = 0; y < shape.length; y++) {
      for (var x = 0; x < shape[y].length; x++) {
        if (shape[y][x] != 0) {
          final bx = px + x;
          final by = py + y;
          if (bx < 0 || bx >= cols || by >= rows) return true;
          if (by < 0) continue;
          if (_board[by][bx] != null) return true;
        }
      }
    }
    return false;
  }

  void _lockPiece() {
    if (_currentTetromino == null) return;
    SoundManager.instance.drop();
    final shape = _currentTetromino!.shape;
    for (var y = 0; y < shape.length; y++) {
      for (var x = 0; x < shape[y].length; x++) {
        if (shape[y][x] != 0) {
          final by = _currentY + y;
          final bx = _currentX + x;
          if (by >= 0 && by < rows && bx >= 0 && bx < cols) {
            _board[by][bx] = _currentTetromino!.color;
          }
        }
      }
    }
    _clearLines();
  }

  void _afterClear() {
    _canHold = true;
    _spawnPiece();
  }

  void _clearLines() {
    final fullRows = <int>[];
    for (var y = rows - 1; y >= 0; y--) {
      if (_board[y].every((cell) => cell != null)) {
        fullRows.add(y);
      }
    }
    if (fullRows.isNotEmpty) {
      _state = _state.copyWith(clearingRows: fullRows);
      _emit();
      Timer(const Duration(milliseconds: 150), () {
        for (final y in fullRows.reversed) {
          _board.removeAt(y);
          _board.insert(0, List.filled(cols, null));
        }
        final cleared = fullRows.length;
        SoundManager.instance.lineClear();
        _totalLines += cleared;
        final points = [0, 100, 300, 500, 800];
        _state = _state.copyWith(
          score: _state.score + (points[cleared] * _level),
          linesCleared: cleared,
          clearingRows: null,
        );
        final newLevel = (_totalLines ~/ 10) + 1;
        if (newLevel > _level) {
          _level = newLevel;
          _state = _state.copyWith(level: _level);
          _tickTimer?.cancel();
          _startTick();
        }
        _emit();
        _afterClear();
      });
    } else {
      _afterClear();
    }
  }

  void moveLeft() {
    if (_state.status != GameStatus.playing || _currentTetromino == null)
      return;
    if (!_collides(_currentTetromino!.shape, _currentX - 1, _currentY)) {
      _currentX--;
      _emit();
    }
  }

  void moveRight() {
    if (_state.status != GameStatus.playing || _currentTetromino == null)
      return;
    if (!_collides(_currentTetromino!.shape, _currentX + 1, _currentY)) {
      _currentX++;
      _emit();
    }
  }

  void moveDown() {
    if (_state.status != GameStatus.playing || _currentTetromino == null)
      return;
    if (!_collides(_currentTetromino!.shape, _currentX, _currentY + 1)) {
      _currentY++;
      _emit();
    } else {
      _lockPiece();
      _emit();
    }
  }

  void rotate() {
    if (_state.status != GameStatus.playing || _currentTetromino == null)
      return;
    final rotated = _currentTetromino!.rotate();
    if (!_collides(rotated, _currentX, _currentY)) {
      SoundManager.instance.rotate();
      _currentTetromino = _currentTetromino!.rotated();
      _emit();
    }
  }

  void hardDrop() {
    if (_state.status != GameStatus.playing || _currentTetromino == null)
      return;
    while (!_collides(_currentTetromino!.shape, _currentX, _currentY + 1)) {
      _currentY++;
    }
    _lockPiece();
    _emit();
  }

  void holdPiece() {
    if (_state.status != GameStatus.playing || _currentTetromino == null) return;
    if (!_superMode || !_canHold) return;
    _canHold = false;

    final current = _currentTetromino!;
    if (_heldTetromino == null) {
      _heldTetromino = current;
      _spawnPiece();
    } else {
      final held = _heldTetromino!;
      _heldTetromino = current;
      _currentTetromino = held;
      _currentX = (cols - held.shape[0].length) ~/ 2;
      _currentY = 0;
    }
    _emit();
  }

  void _tick() {
    moveDown();
    _updateElapsedTime();
    _emit();
  }

  void _startTick() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(
      Duration(milliseconds: _tickMs),
      (_) => _tick(),
    );
  }

  void _updateElapsedTime() {
    final now = DateTime.now();
    final elapsed = _startTime != null
        ? _accumulatedTime + now.difference(_startTime!)
        : _accumulatedTime;
    _state = _state.copyWith(elapsedTime: elapsed);
  }

  void _emit() {
    _state = _state.copyWith(
      board: _board,
      currentPiece: _currentTetromino?.shape,
      currentPieceColor: _currentTetromino?.color,
      currentX: _currentX,
      currentY: _currentY,
      heldPiece: _heldTetromino?.shape,
      heldPieceColor: _heldTetromino?.color,
      canHold: _canHold,
      superMode: _superMode,
    );
    _stateController.add(_state);
  }

  @override
  Future<SaveData> save() async {
    final boardJson = _board
        .map(
          (row) => row
              .map((c) => c?.toARGB32().toRadixString(16).padLeft(8, '0'))
              .toList(),
        )
        .toList();
    return SaveData(
      gameId: 'tetris',
      version: 2,
      savedAt: DateTime.now(),
      data: {
        'score': _state.score,
        'elapsedMs': _state.elapsedTime.inMilliseconds,
        'board': boardJson,
        'level': _level,
        'totalLines': _totalLines,
        'superMode': _superMode,
        'canHold': _canHold,
        if (_heldTetromino != null) 'heldShape': _heldTetromino!.shape,
        if (_heldTetromino != null) 'heldColor': _heldTetromino!.color.toARGB32(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _initBoard();
    _level = (json['level'] ?? 1) as int;
    _totalLines = (json['totalLines'] ?? 0) as int;
    _canHold = (json['canHold'] ?? true) as bool;
    final boardJson = json['board'] as List;
    for (var y = 0; y < boardJson.length && y < rows; y++) {
      final row = boardJson[y] as List;
      for (var x = 0; x < row.length && x < cols; x++) {
        final hex = row[x] as String?;
        if (hex != null) {
          _board[y][x] = Color(int.parse(hex, radix: 16));
        }
      }
    }
    _spawnPiece();
    final heldShape = json['heldShape'] as List?;
    if (heldShape != null) {
      _heldTetromino = Tetromino.fromShape(
        heldShape.map((r) => (r as List).cast<int>().toList()).toList(),
        Color(json['heldColor'] as int),
      );
    }
    _state = _state.copyWith(
      score: (json['score'] ?? 0) as int,
      elapsedTime: Duration(milliseconds: (json['elapsedMs'] ?? 0) as int),
      board: _board,
      level: _level,
    );
    _emit();
  }
}
