import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_snake/src/snake_game.dart';
import 'package:game_snake/src/snake_state.dart';

void main() {
  group('SnakeGame', () {
    late SnakeGame game;

    setUp(() {
      game = SnakeGame(gridWidth: 10, gridHeight: 10, tickMs: 50);
    });

    tearDown(() {
      game.dispose();
    });

    test('initial state is idle', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
    });

    test('start sets status to playing', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('snake starts with 3 segments', () {
      game.start();
      final state = game.state as SnakeState;
      expect(state.snake.length, 3);
    });

    test('pause sets status to paused', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
    });

    test('resume sets status to playing', () {
      game.start();
      game.pause();
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('direction change does not allow reverse', () {
      game.start();
      game.changeDirection(Direction.left);
      final state = game.state as SnakeState;
      expect(state.direction, isNot(Direction.left));
    });

    test('save and load restores state', () async {
      game.start();
      final save = await game.save();
      final newGame = SnakeGame(gridWidth: 10, gridHeight: 10);
      await newGame.load(save);
      final loadedState = newGame.state as SnakeState;
      expect(loadedState.score, save.data['score']);
      newGame.dispose();
    });
  });
}
