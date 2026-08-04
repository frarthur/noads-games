import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_pinguin/src/pinguin_game.dart';
import 'package:game_pinguin/src/pinguin_state.dart';

void main() {
  group('PinguinGame', () {
    late PinguinGame game;

    setUp(() {
      game = PinguinGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      final state = game.state as PinguinState;
      expect(state.isPlaying, false);
      expect(state.currentBlock, 0);
      expect(state.multiplier, 1.0);
      expect(state.crashed, false);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('cannot cash out before bet', () async {
      game.start();
      await game.cashOut();
      final state = game.state as PinguinState;
      expect(state.cashedOut, false);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = PinguinGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.status, GameStatus.idle);
      newGame.dispose();
    });
  });
}
