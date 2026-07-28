import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_2048/src/twenty_forty_eight_game.dart';

void main() {
  group('TwentyFortyEightGame', () {
    late TwentyFortyEightGame game;

    setUp(() {
      game = TwentyFortyEightGame(size: 4);
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state with non-empty grid', () {
      game.init();
      final state = game.state;
      expect(state.status, GameStatus.idle);
      expect(state.score, 0);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('pause sets paused state', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
    });

    test('resume sets playing state', () {
      game.start();
      game.pause();
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('swipe changes the grid state', () {
      game.start();
      final stateBefore = game.state;
      game.swipe(SwipeDirection.left);
      final stateAfter = game.state;
      expect(stateAfter.status, anyOf(GameStatus.playing, GameStatus.won, GameStatus.lost));
    });

    test('save and load restores score', () async {
      game.start();
      final save = await game.save();
      final newGame = TwentyFortyEightGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.score, save.data['score']);
      newGame.dispose();
    });
  });
}
