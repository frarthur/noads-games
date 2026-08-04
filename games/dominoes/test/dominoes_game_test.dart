import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_dominoes/src/dominoes_game.dart';

void main() {
  group('DominoesGame', () {
    late DominoesGame game;

    setUp(() {
      game = DominoesGame();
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

    test('initial hands have 7 tiles each', () {
      game.start();
      final state = game.state;
      expect(state.playerCount, 7);
      expect(state.aiCount, 7);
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
      final newGame = DominoesGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.playerCount, 7);
      newGame.dispose();
    });
  });
}
