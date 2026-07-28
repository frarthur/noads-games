import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_tetris/src/tetris_game.dart';

void main() {
  group('TetrisGame', () {
    late TetrisGame game;

    setUp(() {
      game = TetrisGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('initial state is idle after init', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
    });

    test('start sets status to playing', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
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

    test('save and load restores score', () async {
      game.start();
      await Future.delayed(const Duration(milliseconds: 100));
      final save = await game.save();
      final newGame = TetrisGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.score, save.data['score']);
      newGame.dispose();
    });
  });
}
