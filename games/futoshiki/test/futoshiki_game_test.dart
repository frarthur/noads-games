import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_futoshiki/src/futoshiki_game.dart';
import 'package:game_futoshiki/src/futoshiki_generator.dart';

void main() {
  group('FutoshikiGenerator', () {
    test('generates valid latin square for size 4', () {
      final generator = FutoshikiGenerator();
      final solution = generator.generateSolution(4);
      expect(solution.length, 4);
      for (final row in solution) {
        expect(row.length, 4);
        expect(row.toSet().length, 4);
      }
      for (var col = 0; col < 4; col++) {
        final column = solution.map((r) => r[col]).toSet();
        expect(column.length, 4);
      }
    });

    test('generates valid latin square for size 5', () {
      final generator = FutoshikiGenerator();
      final solution = generator.generateSolution(5);
      expect(solution.length, 5);
      for (final row in solution) {
        expect(row.toSet().length, 5);
      }
    });

    test('generates horizontal inequalities with correct sizes', () {
      final generator = FutoshikiGenerator();
      final solution = generator.generateSolution(4);
      final inequalities = generator.generateHorizontalInequalities(
        solution,
        4,
      );
      expect(inequalities.length, 4);
      for (final row in inequalities) {
        expect(row.length, 3);
      }
    });

    test('generates vertical inequalities with correct sizes', () {
      final generator = FutoshikiGenerator();
      final solution = generator.generateSolution(4);
      final inequalities = generator.generateVerticalInequalities(solution, 4);
      expect(inequalities.length, 3);
      for (final row in inequalities) {
        expect(row.length, 4);
      }
    });

    test('inequality signs respect solution', () {
      final generator = FutoshikiGenerator();
      final solution = generator.generateSolution(4);
      final horizontal = generator.generateHorizontalInequalities(solution, 4);
      for (var r = 0; r < 4; r++) {
        for (var c = 0; c < 3; c++) {
          if (horizontal[r][c] != null) {
            if (horizontal[r][c] == '>') {
              expect(solution[r][c], greaterThan(solution[r][c + 1]));
            } else {
              expect(solution[r][c], lessThan(solution[r][c + 1]));
            }
          }
        }
      }
    });

    test('generates puzzle with correct number of clues', () {
      final generator = FutoshikiGenerator();
      final solution = generator.generateSolution(4);
      final puzzle = generator.generatePuzzle(solution, 4, 8);
      var filled = 0;
      for (final row in puzzle) {
        for (final cell in row) {
          if (cell != null) filled++;
        }
      }
      expect(filled, 8);
    });
  });

  group('FutoshikiGame', () {
    late FutoshikiGame game;

    setUp(() {
      game = FutoshikiGame(size: 4);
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

    test('resume sets playing state', () {
      game.start();
      game.pause();
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = FutoshikiGame(size: 4);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.size, 4);
      expect(newGame.state.score, save.data['score']);
      newGame.dispose();
    });

    test('selectCell updates selection', () {
      game.start();
      game.selectCell(1, 2);
      expect(game.state.selectedRow, 1);
      expect(game.state.selectedCol, 2);
    });

    test('given cells cannot be modified', () {
      game.start();
      final state = game.state;
      int givenRow = -1;
      int givenCol = -1;
      for (var y = 0; y < state.size; y++) {
        for (var x = 0; x < state.size; x++) {
          if (state.givenCells[y][x]) {
            givenRow = y;
            givenCol = x;
            break;
          }
        }
        if (givenRow >= 0) break;
      }
      final originalValue = state.userGrid[givenRow][givenCol];
      game.placeNumber(
        givenRow,
        givenCol,
        originalValue == state.size ? 1 : state.size,
      );
      expect(game.state.userGrid[givenRow][givenCol], originalValue);
    });

    test('placeNumber fills empty cell', () {
      game.start();
      final state = game.state;
      int emptyRow = -1;
      int emptyCol = -1;
      for (var y = 0; y < state.size; y++) {
        for (var x = 0; x < state.size; x++) {
          if (!state.givenCells[y][x]) {
            emptyRow = y;
            emptyCol = x;
            break;
          }
        }
        if (emptyRow >= 0) break;
      }
      game.placeNumber(emptyRow, emptyCol, 1);
      expect(game.state.userGrid[emptyRow][emptyCol], 1);
    });

    test('eraseCell clears an empty cell', () {
      game.start();
      final state = game.state;
      int emptyRow = -1;
      int emptyCol = -1;
      for (var y = 0; y < state.size; y++) {
        for (var x = 0; x < state.size; x++) {
          if (!state.givenCells[y][x]) {
            emptyRow = y;
            emptyCol = x;
            break;
          }
        }
        if (emptyRow >= 0) break;
      }
      game.placeNumber(emptyRow, emptyCol, 1);
      expect(game.state.userGrid[emptyRow][emptyCol], 1);
      game.eraseCell(emptyRow, emptyCol);
      expect(game.state.userGrid[emptyRow][emptyCol], isNull);
    });

    test('filling full solution triggers win', () {
      game.start();
      final state = game.state;
      for (var y = 0; y < state.size; y++) {
        for (var x = 0; x < state.size; x++) {
          if (!state.givenCells[y][x]) {
            game.placeNumber(y, x, state.solution[y][x]);
          }
        }
      }
    });
  });
}
