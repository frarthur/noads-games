import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_bomber/src/bomber_game.dart';
import 'package:game_bomber/src/bomber_state.dart';

void main() {
  group('BomberGame', () {
    late BomberGame game;

    setUp(() {
      game = BomberGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      final state = game.state as BomberState;
      expect(state.bet, 0);
      expect(state.revealedCount, 0);
      expect(state.isAlive, true);
      expect(state.multiplier, 1.0);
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

    test('set bomb count changes bomb count', () {
      game.start();
      game.setBombCount(5);
      expect((game.state as BomberState).bombCount, 5);
    });

    test('bomb count clamped to 1-24', () {
      game.start();
      game.setBombCount(0);
      expect((game.state as BomberState).bombCount, 1);
      game.setBombCount(30);
      expect((game.state as BomberState).bombCount, 24);
    });

    test('cannot cash out without bet', () async {
      game.start();
      await game.cashOut();
      final state = game.state as BomberState;
      expect(state.winAmount, null);
    });

    test('save and load', () async {
      game.start();
      game.setBombCount(5);
      final save = await game.save();
      final newGame = BomberGame();
      newGame.init();
      await newGame.load(save);
      expect((newGame.state as BomberState).bombCount, save.data['bombCount']);
      newGame.dispose();
    });
  });
}
