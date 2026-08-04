import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_mancala/src/mancala_game.dart';

void main() {
  group('MancalaGame', () {
    late MancalaGame game;

    setUp(() {
      game = MancalaGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('initial board has 4 stones per pit', () {
      game.start();
      final state = game.state;
      expect(state.pits.every((s) => s == 4), isTrue);
      expect(state.storePlayer, 0);
      expect(state.storeAi, 0);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = MancalaGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.pits.length, 12);
      newGame.dispose();
    });
  });
}
