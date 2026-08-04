import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_checkers/src/checkers_game.dart';

void main() {
  group('CheckersGame', () {
    late CheckersGame game;

    setUp(() {
      game = CheckersGame();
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

    test('initial board has correct piece counts', () {
      game.start();
      final state = game.state;
      expect(state.redCount, 12);
      expect(state.blackCount, 12);
      expect(state.currentPlayer, 1);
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
      final newGame = CheckersGame();
      newGame.init();
      await newGame.load(save);
      final state = newGame.state;
      expect(state.redCount, 12);
      newGame.dispose();
    });
  });
}
