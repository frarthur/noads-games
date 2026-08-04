import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_four_two_one/src/four_two_one_game.dart';

void main() {
  group('FourTwoOneGame', () {
    late FourTwoOneGame game;

    setUp(() {
      game = FourTwoOneGame();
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

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('initial state has correct defaults', () {
      game.start();
      final state = game.state;
      expect(state.rollsLeft, 3);
      expect(state.turnsPlayed, 0);
      expect(state.diceValues, [0, 0, 0]);
      expect(state.lockedDice, [false, false, false]);
      expect(state.history, isEmpty);
    });

    test('rollDice sets all dice values', () {
      game.start();
      game.rollDice();
      final state = game.state;
      expect(state.rollsLeft, 2);
      for (final v in state.diceValues) {
        expect(v, inInclusiveRange(1, 6));
      }
    });

    test('done commits turn and resets for next', () {
      game.start();
      game.rollDice();
      game.done();
      final state = game.state;
      expect(state.turnsPlayed, 1);
      expect(state.history.length, 1);
      expect(state.diceValues, [0, 0, 0]);
      expect(state.rollsLeft, 3);
    });

    test('game ends after 10 turns', () {
      game.start();
      for (var i = 0; i < 10; i++) {
        game.rollDice();
        game.done();
      }
      expect(game.state.status, GameStatus.won);
      expect(game.state.turnsPlayed, 10);
    });

    test('evaluateCombination returns valid string', () {
      game.start();
      game.rollDice();
      final result = game.evaluateCombination();
      expect(result, isNotEmpty);
      expect(
        result,
        anyOf([
          equals('421'),
          contains('brelan'),
          contains('suite'),
          contains('pts'),
        ]),
      );
    });

    test('save and load', () async {
      game.start();
      game.rollDice();
      game.done();
      final save = await game.save();
      final newGame = FourTwoOneGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.score, save.data['score']);
      expect(newGame.state.turnsPlayed, save.data['turnsPlayed']);
      newGame.dispose();
    });

    test('bestCombination returns best result', () {
      game.start();
      for (var i = 0; i < 10; i++) {
        game.rollDice();
        game.done();
      }
      final best = game.getBestCombination();
      expect(best, isNotEmpty);
      expect(best.length, 1);
    });
  });

  group('FourTwoOneGame two-player', () {
    late FourTwoOneGame game;

    setUp(() {
      game = FourTwoOneGame(isTwoPlayer: true);
    });

    tearDown(() {
      game.dispose();
    });

    test('starts with player 1', () {
      game.start();
      expect(game.state.currentPlayer, 1);
      expect(game.state.isTwoPlayer, isTrue);
    });

    test('switch to player 2 after 5 turns', () {
      game.start();
      for (var i = 0; i < 5; i++) {
        game.rollDice();
        game.done();
      }
      expect(game.state.currentPlayer, 2);
    });

    test('total turns is 10 in two-player mode', () {
      game.start();
      for (var i = 0; i < 10; i++) {
        game.rollDice();
        game.done();
      }
      expect(game.state.status, GameStatus.won);
      expect(game.state.player1History.length, 5);
      expect(game.state.player2History.length, 5);
    });

    test('player histories are separate', () {
      game.start();
      for (var i = 0; i < 10; i++) {
        game.rollDice();
        game.done();
      }
      expect(game.state.player1History.length, 5);
      expect(game.state.player2History.length, 5);
      expect(game.state.player1History, isNot(equals(game.state.player2History)));
    });

    test('save and load preserves player data', () async {
      game.start();
      game.rollDice();
      game.done();
      game.rollDice();
      game.done();
      final save = await game.save();
      final newGame = FourTwoOneGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.isTwoPlayer, isTrue);
      expect(newGame.state.player1History, isNotEmpty);
      newGame.dispose();
    });
  });
}
