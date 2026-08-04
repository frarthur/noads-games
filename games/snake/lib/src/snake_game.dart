import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';
import 'package:sound_engine/sound_engine.dart';

import 'snake_state.dart';

class SnakeGame extends GameInstance {
  final int _gridWidth;
  final int _gridHeight;
  final int _tickMs;

  @override
  late SnakeState state;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  Timer? _tickTimer;
  final Random _random = Random();
  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  SnakeGame({int gridWidth = 20, int gridHeight = 20, int tickMs = 200})
    : _gridWidth = gridWidth,
      _gridHeight = gridHeight,
      _tickMs = tickMs {
    _initState();
  }

  void _initState() {
    final startX = _gridWidth ~/ 2;
    final startY = _gridHeight ~/ 2;
    final initialSnake = [
      Point(startX, startY),
      Point(startX - 1, startY),
      Point(startX - 2, startY),
    ];
    state = SnakeState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      snake: initialSnake,
      food: const Point(-1, -1),
      direction: Direction.right,
      gridWidth: _gridWidth,
      gridHeight: _gridHeight,
    );
    state = state.copyWith(food: _randomFood());
  }

  Point<int> _randomFood() {
    int x, y;
    do {
      x = _random.nextInt(_gridWidth);
      y = _random.nextInt(_gridHeight);
    } while (state.snake.contains(Point(x, y)));
    return Point(x, y);
  }

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  @override
  void init() {
    _initState();
    _emit();
  }

  @override
  void start() {
    _initState();
    state = state.copyWith(status: GameStatus.playing);
    _startTime = DateTime.now();
    _accumulatedTime = Duration.zero;
    _emit();
    _startTick();
  }

  @override
  void pause() {
    _tickTimer?.cancel();
    _pauseTime = DateTime.now();
    state = state.copyWith(status: GameStatus.paused);
    _emit();
  }

  @override
  void resume() {
    if (_pauseTime != null && _startTime != null) {
      _startTime = _startTime!.add(DateTime.now().difference(_pauseTime!));
    }
    state = state.copyWith(status: GameStatus.playing);
    _emit();
    _startTick();
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _stateController.close();
  }

  void changeDirection(Direction newDirection) {
    if (state.status != GameStatus.playing) return;

    final opposite = _oppositeDirection(state.direction);
    if (newDirection == opposite) return;

    state = state.copyWith(direction: newDirection);
    _emit();
  }

  Direction _oppositeDirection(Direction d) {
    switch (d) {
      case Direction.up:
        return Direction.down;
      case Direction.down:
        return Direction.up;
      case Direction.left:
        return Direction.right;
      case Direction.right:
        return Direction.left;
    }
  }

  void _startTick() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(
      Duration(milliseconds: _tickMs),
      (_) => _tick(),
    );
  }

  void _tick() {
    if (state.status != GameStatus.playing) return;

    final head = state.snake.first;
    Point<int> newHead;
    switch (state.direction) {
      case Direction.up:
        newHead = Point(head.x, head.y - 1);
      case Direction.down:
        newHead = Point(head.x, head.y + 1);
      case Direction.left:
        newHead = Point(head.x - 1, head.y);
      case Direction.right:
        newHead = Point(head.x + 1, head.y);
    }

    if (newHead.x < 0) newHead = Point(_gridWidth - 1, newHead.y);
    if (newHead.x >= _gridWidth) newHead = Point(0, newHead.y);
    if (newHead.y < 0) newHead = Point(newHead.x, _gridHeight - 1);
    if (newHead.y >= _gridHeight) newHead = Point(newHead.x, 0);

    final hitSelf = state.snake.contains(newHead);

    if (hitSelf) {
      SoundManager.instance.die();
      state = state.copyWith(status: GameStatus.lost);
      _tickTimer?.cancel();
      _updateElapsedTime();
      _emit();
      return;
    }

    final ateFood = newHead == state.food;

    final newSnake = <Point<int>>[newHead, ...state.snake];
    if (!ateFood) {
      newSnake.removeLast();
    }

    state = state.copyWith(
      snake: newSnake,
      food: ateFood ? _randomFood() : state.food,
      score: state.score + (ateFood ? 10 : 0),
    );
    if (ateFood) {
      SoundManager.instance.eat();
    }
    _updateElapsedTime();
    _emit();
  }

  void _updateElapsedTime() {
    final now = DateTime.now();
    final elapsed = _startTime != null
        ? _accumulatedTime + now.difference(_startTime!)
        : _accumulatedTime;
    state = state.copyWith(elapsedTime: elapsed);
  }

  void _emit() {
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'snake',
      version: 1,
      savedAt: DateTime.now(),
      data: state.toJson(),
    );
  }

  @override
  Future<void> load(SaveData data) async {
    state = SnakeState.fromJson(data.data);
    _emit();
  }
}
