import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_nonogram/src/nonogram_generator.dart';
import 'package:game_nonogram/src/nonogram_game.dart';

void main() {
  group('NonogramGenerator', () {
    test('generates valid solution for 5x5', () {
      final generator = NonogramGenerator();
      final solution = generator.generateSolution(5, 0.48);
      expect(solution.length, 5);
      for (final row in solution) {
        expect(row.length, 5);
      }
      final rowClues = generator.buildRowClues(solution);
      final colClues = generator.buildColClues(solution);
      expect(rowClues.length, 5);
      expect(colClues.length, 5);
      for (final clues in rowClues) {
        expect(clues.isNotEmpty, isTrue);
      }
      for (final clues in colClues) {
        expect(clues.isNotEmpty, isTrue);
      }
    });

    test('generates valid solution for 10x10', () {
      final generator = NonogramGenerator();
      final solution = generator.generateSolution(10, 0.50);
      expect(solution.length, 10);
      final rowClues = generator.buildRowClues(solution);
      final colClues = generator.buildColClues(solution);
      for (final clues in rowClues) {
        expect(clues.isNotEmpty, isTrue);
      }
      for (final clues in colClues) {
        expect(clues.isNotEmpty, isTrue);
      }
    });
  });

  group('NonogramGame', () {
    late NonogramGame game;

    setUp(() {
      game = NonogramGame(size: 5, fillRatio: 0.48);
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

    test('pause sets paused state', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
    });

    test('cellTap toggles 0 -> 1 -> -1 -> 0', () {
      game.start();
      game.cellTap(2, 2);
      expect(game.state.userGrid[2][2], 1);
      game.cellTap(2, 2);
      expect(game.state.userGrid[2][2], -1);
      game.cellTap(2, 2);
      expect(game.state.userGrid[2][2], 0);
    });

    test('cellCross toggles -1 <-> 0', () {
      game.start();
      game.cellCross(1, 1);
      expect(game.state.userGrid[1][1], -1);
      game.cellCross(1, 1);
      expect(game.state.userGrid[1][1], 0);
    });

    test('cellCross turns filled cell to cross', () {
      game.start();
      game.cellTap(0, 0);
      expect(game.state.userGrid[0][0], 1);
      game.cellCross(0, 0);
      expect(game.state.userGrid[0][0], -1);
    });

    test('save and load', () async {
      game.start();
      game.cellTap(2, 2);
      game.cellTap(3, 3);
      final save = await game.save();
      final newGame = NonogramGame(size: 5, fillRatio: 0.48);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.userGrid[2][2], 1);
      expect(newGame.state.userGrid[3][3], 1);
      newGame.dispose();
    });
  });
}
