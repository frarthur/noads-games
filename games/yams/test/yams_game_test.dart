import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_yams/src/yams_game.dart';

void main() {
  group('YamsGame', () {
    late YamsGame game;

    setUp(() {
      game = YamsGame();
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

    test('start resets dice to -1 and rolls to 3', () {
      game.start();
      final state = game.state;
      expect(state.diceValues, List.filled(5, -1));
      expect(state.rollsLeft, 3);
      expect(state.totalScore, 0);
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

    test('rollDice decreases rollsLeft', () {
      game.start();
      final before = game.state.rollsLeft;
      game.rollDice();
      final after = game.state.rollsLeft;
      expect(after, before - 1);
    });

    test('rollDice populates all dice with values 1-6', () {
      game.start();
      game.rollDice();
      final state = game.state;
      for (final val in state.diceValues) {
        expect(val, inInclusiveRange(1, 6));
      }
    });

    test('cannot roll with 0 rolls left', () {
      game.start();
      game.rollDice();
      game.rollDice();
      game.rollDice();
      final rollsLeft = game.state.rollsLeft;
      expect(rollsLeft, 0);
      game.rollDice();
      expect(game.state.rollsLeft, 0);
    });

    test('toggleLock toggles a rolled die', () {
      game.start();
      game.rollDice();
      game.toggleLock(0);
      expect(game.state.lockedDice[0], isTrue);
      game.toggleLock(0);
      expect(game.state.lockedDice[0], isFalse);
    });

    test('locked dice keep same value when rolling again', () {
      game.start();
      game.rollDice();
      game.toggleLock(0);
      final lockedVal = game.state.diceValues[0];
      game.rollDice();
      expect(game.state.diceValues[0], lockedVal);
    });

    test('selectCategory records score and resets dice', () {
      game.start();
      game.rollDice();
      game.selectCategory('ones');
      final after = game.state;
      expect(after.scores['ones'], isNotNull);
      expect(after.diceValues, List.filled(5, -1));
      expect(after.rollsLeft, 3);
    });

    test('cannot select already filled category', () {
      game.start();
      game.rollDice();
      game.selectCategory('ones');
      final firstScore = game.state.scores['ones'];
      game.rollDice();
      game.selectCategory('ones');
      final secondScore = game.state.scores['ones'];
      expect(secondScore, firstScore);
    });

    test('game ends when all categories filled', () {
      game.start();
      for (final cat in YamsGame.allCategories) {
        game.rollDice();
        game.selectCategory(cat);
      }
      expect(game.state.status, GameStatus.won);
    });

    test('save and load restores state', () async {
      game.start();
      game.rollDice();
      game.rollDice();
      game.selectCategory('chance');
      final save = await game.save();
      final newGame = YamsGame();
      newGame.init();
      await newGame.load(save);
      final newState = newGame.state;
      final oldState = game.state;
      expect(newState.totalScore, oldState.totalScore);
      expect(newState.scores['chance'], oldState.scores['chance']);
      newGame.dispose();
    });

    test('cannot select category before rolling', () {
      game.start();
      game.selectCategory('ones');
      expect(game.state.scores['ones'], isNull);
    });
  });

  group('YamsGame two-player', () {
    late YamsGame game;

    setUp(() {
      game = YamsGame(isTwoPlayer: true);
    });

    tearDown(() {
      game.dispose();
    });

    test('starts with player 1', () {
      game.start();
      expect(game.state.currentPlayer, 1);
      expect(game.state.isTwoPlayer, isTrue);
    });

    test('switches player after selecting category', () {
      game.start();
      game.rollDice();
      game.selectCategory('ones');
      expect(game.state.currentPlayer, 2);
      expect(game.state.player1Scores['ones'], isNotNull);
    });

    test('switches back to player 1 after player 2 turn', () {
      game.start();
      game.rollDice();
      game.selectCategory('ones');
      game.rollDice();
      game.selectCategory('ones');
      expect(game.state.currentPlayer, 1);
    });

    test('player scores are tracked separately', () {
      game.start();
      game.rollDice();
      game.selectCategory('ones');
      game.rollDice();
      game.selectCategory('ones');
      expect(game.state.player1Scores['ones'], isNotNull);
      expect(game.state.player2Scores['ones'], isNotNull);
      expect(
        game.state.player1Scores['ones'],
        isNot(game.state.player2Scores['ones']),
      );
    });

    test('game ends only when both players fill all categories', () {
      game.start();
      for (final cat in YamsGame.allCategories) {
        game.rollDice();
        game.selectCategory(cat); // player 1
        expect(game.state.status, GameStatus.playing);
        game.rollDice();
        game.selectCategory(cat); // player 2
      }
      expect(game.state.status, GameStatus.won);
    });

    test('save and load preserves player data', () async {
      game.start();
      game.rollDice();
      game.selectCategory('ones');
      game.rollDice();
      game.selectCategory('ones');
      game.rollDice();
      game.selectCategory('twos');
      final save = await game.save();
      final newGame = YamsGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.isTwoPlayer, isTrue);
      expect(newGame.state.player1Scores['ones'], isNotNull);
      expect(newGame.state.player2Scores['ones'], isNotNull);
      expect(newGame.state.player1Scores['twos'], isNotNull);
      newGame.dispose();
    });
  });

  group('YamsGame scoring', () {
    test('ones sums dice with value 1', () {
      final score = YamsGame.calculateCategoryScore('ones', [1, 1, 3, 4, 5]);
      expect(score, 2);
    });

    test('twos sums dice with value 2', () {
      final score = YamsGame.calculateCategoryScore('twos', [2, 2, 2, 1, 5]);
      expect(score, 6);
    });

    test('threes sums dice with value 3', () {
      final score = YamsGame.calculateCategoryScore('threes', [3, 3, 3, 3, 1]);
      expect(score, 12);
    });

    test('fours sums dice with value 4', () {
      final score = YamsGame.calculateCategoryScore('fours', [4, 4, 2, 1, 6]);
      expect(score, 8);
    });

    test('fives sums dice with value 5', () {
      final score = YamsGame.calculateCategoryScore('fives', [5, 5, 5, 5, 5]);
      expect(score, 25);
    });

    test('sixes sums dice with value 6', () {
      final score = YamsGame.calculateCategoryScore('sixes', [6, 1, 2, 3, 4]);
      expect(score, 6);
    });

    test('three of a kind scores sum when 3 match', () {
      final score = YamsGame.calculateCategoryScore('threeOfAKind', [
        3,
        3,
        3,
        4,
        5,
      ]);
      expect(score, 18);
    });

    test('three of a kind scores 0 when no 3 match', () {
      final score = YamsGame.calculateCategoryScore('threeOfAKind', [
        3,
        3,
        4,
        4,
        5,
      ]);
      expect(score, 0);
    });

    test('four of a kind scores sum when 4 match', () {
      final score = YamsGame.calculateCategoryScore('fourOfAKind', [
        4,
        4,
        4,
        4,
        2,
      ]);
      expect(score, 18);
    });

    test('four of a kind scores 0 when no 4 match', () {
      final score = YamsGame.calculateCategoryScore('fourOfAKind', [
        4,
        4,
        4,
        1,
        2,
      ]);
      expect(score, 0);
    });

    test('full house scores 25', () {
      final score = YamsGame.calculateCategoryScore('fullHouse', [
        3,
        3,
        3,
        5,
        5,
      ]);
      expect(score, 25);
    });

    test('full house scores 0 when not full house', () {
      final score = YamsGame.calculateCategoryScore('fullHouse', [
        3,
        3,
        4,
        5,
        5,
      ]);
      expect(score, 0);
    });

    test('small straight scores 30 for 1-2-3-4-5', () {
      final score = YamsGame.calculateCategoryScore('smallStraight', [
        1,
        2,
        3,
        4,
        5,
      ]);
      expect(score, 30);
    });

    test('small straight works with unordered dice', () {
      final score = YamsGame.calculateCategoryScore('smallStraight', [
        5,
        3,
        1,
        4,
        2,
      ]);
      expect(score, 30);
    });

    test('large straight scores 40 for 2-3-4-5-6', () {
      final score = YamsGame.calculateCategoryScore('largeStraight', [
        2,
        3,
        4,
        5,
        6,
      ]);
      expect(score, 40);
    });

    test('large straight works with unordered dice', () {
      final score = YamsGame.calculateCategoryScore('largeStraight', [
        6,
        4,
        3,
        5,
        2,
      ]);
      expect(score, 40);
    });

    test('yahtzee scores 50 for 5 of a kind', () {
      final score = YamsGame.calculateCategoryScore('yahtzee', [6, 6, 6, 6, 6]);
      expect(score, 50);
    });

    test('yahtzee scores 0 for non yahtzee', () {
      final score = YamsGame.calculateCategoryScore('yahtzee', [6, 6, 6, 6, 5]);
      expect(score, 0);
    });

    test('chance sums all dice', () {
      final score = YamsGame.calculateCategoryScore('chance', [1, 2, 3, 4, 5]);
      expect(score, 15);
    });
  });
}
