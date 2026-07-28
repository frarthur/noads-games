import 'dart:math';

import 'package:game_engine/game_engine.dart';

enum Direction { up, down, left, right }

class SnakeState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<Point<int>> snake;
  final Point<int> food;
  final Direction direction;
  final int gridWidth;
  final int gridHeight;

  const SnakeState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.snake,
    required this.food,
    required this.direction,
    this.gridWidth = 20,
    this.gridHeight = 20,
  });

  SnakeState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<Point<int>>? snake,
    Point<int>? food,
    Direction? direction,
    int? gridWidth,
    int? gridHeight,
  }) {
    return SnakeState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      snake: snake ?? this.snake,
      food: food ?? this.food,
      direction: direction ?? this.direction,
      gridWidth: gridWidth ?? this.gridWidth,
      gridHeight: gridHeight ?? this.gridHeight,
    );
  }

  Map<String, dynamic> toJson() => {
    'score': score,
    'elapsedMs': elapsedTime.inMilliseconds,
    'snake': snake.map((p) => [p.x, p.y]).toList(),
    'food': [food.x, food.y],
    'direction': direction.name,
    'gridWidth': gridWidth,
    'gridHeight': gridHeight,
  };

  factory SnakeState.fromJson(Map<String, dynamic> json) => SnakeState(
    status: GameStatus.idle,
    score: json['score'] as int,
    elapsedTime: Duration(milliseconds: json['elapsedMs'] as int),
    snake: (json['snake'] as List)
        .map((e) => Point<int>(e[0] as int, e[1] as int))
        .toList(),
    food: Point<int>(json['food'][0] as int, json['food'][1] as int),
    direction: Direction.values.firstWhere((d) => d.name == json['direction']),
    gridWidth: json['gridWidth'] as int,
    gridHeight: json['gridHeight'] as int,
  );
}
