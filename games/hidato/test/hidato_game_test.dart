import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_hidato/src/hidato_generator.dart';
import 'package:game_hidato/src/hidato_game.dart';

void main() {
  group('HidatoGenerator', () {
    test('generates valid solution for 5x5', () {
      final generator = HidatoGenerator();
      final solution = generator.generateSolution(5);
      expect(solution.length, 5);
      for (final row in solution) {
        expect(row.length, 5);
        for (final cell in row) {
          expect(cell, greaterThan(0));
          expect(cell, lessThanOrEqualTo(25));
        }
      }
      final values = solution.expand((r) => r).toSet();
      expect(values.length, 25);
    });

    test('generates puzzle with given numbers', () {
      final generator = HidatoGenerator();
      final solution = generator.generateSolution(5);
      final puzzle = generator.generatePuzzle(solution, 8);
      final given = puzzle.expand((r) => r).where((v) => v != null).length;
      expect(given, 8);
      var hasGiven = false;
      for (final row in puzzle) {
        for (final cell in row) {
          if (cell != null) {
            hasGiven = true;
            break;
          }
        }
        if (hasGiven) break;
      }
      expect(hasGiven, isTrue);
    });
  });

  group('HidatoGame', () {
    late HidatoGame game;

    setUp(() {
      game = HidatoGame(size: 5, numGiven: 8);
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

    test('selectCell selects a cell', () {
      game.start();
      game.selectCell(2, 2);
      expect(game.state.selectedRow, 2);
      expect(game.state.selectedCol, 2);
    });

    test('placeNumber on a non-given cell sets the number', () {
      game.start();
      final row = 0;
      final col = 0;
      if (!game.state.givenCells[row][col]) {
        game.selectCell(row, col);
        game.placeNumber(5);
        expect(game.state.userGrid[row][col], 5);
      }
    });

    test('eraseCell clears a non-given cell', () {
      game.start();
      final row = 0;
      final col = 0;
      if (!game.state.givenCells[row][col]) {
        game.selectCell(row, col);
        game.placeNumber(5);
        game.eraseCell(row, col);
        expect(game.state.userGrid[row][col], isNull);
      }
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = HidatoGame(size: 5, numGiven: 8);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.size, 5);
      newGame.dispose();
    });
  });
}
