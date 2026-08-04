import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_roulette/src/roulette_game.dart';
import 'package:game_roulette/src/roulette_state.dart';

void main() {
  group('RouletteGame', () {
    late RouletteGame game;

    setUp(() {
      game = RouletteGame();
    });

    tearDown(() {
      game.dispose();
    });

    test('init sets idle state with empty bets', () {
      game.init();
      expect(game.state.status, GameStatus.idle);
      final state = game.state as RouletteState;
      expect(state.bets, isEmpty);
      expect(state.isSpinning, false);
      expect(state.lastResult, null);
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

    test('cannot spin with no bets', () async {
      game.start();
      await game.spin();
      expect((game.state as RouletteState).lastResult, null);
    });

    test('clear bets resets state', () {
      game.start();
      game.clearBets();
      final state = game.state as RouletteState;
      expect(state.bets, isEmpty);
      expect(state.lastResult, null);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = RouletteGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.status, GameStatus.idle);
      newGame.dispose();
    });

    test('red numbers list is correct', () {
      expect(RouletteGame.redNumbers.contains(1), true);
      expect(RouletteGame.redNumbers.contains(2), false);
      expect(RouletteGame.redNumbers.contains(0), false);
    });
  });
}
