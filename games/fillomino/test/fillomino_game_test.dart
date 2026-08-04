import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_fillomino/src/fillomino_generator.dart';
import 'package:game_fillomino/src/fillomino_game.dart';

void main() {
  group('FillominoGenerator', () {
    test('generates valid solution for 5x5', () {
      final generator = FillominoGenerator();
      final solution = generator.generateSolution(5);
      expect(solution.length, 5);
      for (final row in solution) {
        expect(row.length, 5);
        for (final cell in row) {
          expect(cell, greaterThan(0));
        }
      }
      expect(generator.isValidSolution(solution), isTrue);
    });

    test('generates valid solution for 6x6', () {
      final generator = FillominoGenerator();
      final solution = generator.generateSolution(6);
      expect(generator.isValidSolution(solution), isTrue);
    });

    test('generates puzzle with given numbers', () {
      final generator = FillominoGenerator();
      final solution = generator.generateSolution(5);
      final puzzle = generator.generatePuzzle(solution, 7);
      final given = puzzle.expand((r) => r).where((v) => v != null).length;
      expect(given, 7);
      final regions = generator.findAllRegions(solution);
      for (final region in regions) {
        var hasGiven = false;
        for (final cell in region.cells) {
          if (puzzle[cell.row][cell.col] != null) {
            hasGiven = true;
            break;
          }
        }
        expect(hasGiven, isTrue);
      }
    });
  });

  group('FillominoGame', () {
    late FillominoGame game;

    setUp(() {
      game = FillominoGame(size: 5, numGiven: 7);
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

    test('cellTap cycles value on non-given cell', () {
      game.start();
      final row = 0;
      final col = 0;
      if (!game.state.givenCells[row][col]) {
        game.cellTap(row, col);
        expect(game.state.userGrid[row][col], 1);
        game.cellTap(row, col);
        expect(game.state.userGrid[row][col], 2);
        for (var i = 0; i < 3; i++) {
          game.cellTap(row, col);
        }
        expect(game.state.userGrid[row][col], 1);
      }
    });

    test('cellTap ignored on given cell', () {
      game.start();
      int givenRow = -1;
      int givenCol = -1;
      for (var y = 0; y < 5; y++) {
        for (var x = 0; x < 5; x++) {
          if (game.state.givenCells[y][x]) {
            givenRow = y;
            givenCol = x;
            break;
          }
        }
        if (givenRow >= 0) break;
      }
      final before = game.state.userGrid[givenRow][givenCol];
      game.cellTap(givenRow, givenCol);
      expect(game.state.userGrid[givenRow][givenCol], before);
    });

    test('eraseCell clears a non-given cell', () {
      game.start();
      final row = 0;
      final col = 0;
      if (!game.state.givenCells[row][col]) {
        game.cellTap(row, col);
        game.eraseCell(row, col);
        expect(game.state.userGrid[row][col], isNull);
      }
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = FillominoGame(size: 5, numGiven: 7);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.size, 5);
      newGame.dispose();
    });
  });
}
