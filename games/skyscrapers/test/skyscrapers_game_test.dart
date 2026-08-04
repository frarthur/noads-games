import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_skyscrapers/src/skyscrapers_game.dart';
import 'package:game_skyscrapers/src/skyscrapers_generator.dart';

void main() {
  group('SkyscrapersGenerator', () {
    test('generates valid 4x4 latin square', () {
      final generator = SkyscrapersGenerator();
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

    test('clue computation is correct', () {
      final generator = SkyscrapersGenerator();
      final grid = [
        [1, 2, 3, 4],
        [2, 3, 4, 1],
        [3, 4, 1, 2],
        [4, 1, 2, 3],
      ];
      final left = generator.computeLeftClues(grid, 4);
      expect(left, [4, 3, 2, 1]);

      final right = generator.computeRightClues(grid, 4);
      expect(right, [1, 2, 2, 2]);
    });

    test('generates puzzle with correct dimensions', () {
      final generator = SkyscrapersGenerator();
      final solution = generator.generateSolution(4);
      final topClues = generator.computeTopClues(solution, 4);
      final bottomClues = generator.computeBottomClues(solution, 4);
      final leftClues = generator.computeLeftClues(solution, 4);
      final rightClues = generator.computeRightClues(solution, 4);

      final (puzzle, givenCells) = generator.generatePuzzle(
        solution,
        topClues,
        bottomClues,
        leftClues,
        rightClues,
        4,
        5,
      );

      expect(puzzle.length, 4);
      var givenCount = 0;
      for (var y = 0; y < 4; y++) {
        for (var x = 0; x < 4; x++) {
          if (givenCells[y][x]) {
            givenCount++;
            expect(puzzle[y][x], solution[y][x]);
          }
        }
      }
      expect(givenCount, greaterThanOrEqualTo(5));
    });
  });

  group('SkyscrapersGame', () {
    late SkyscrapersGame game;

    setUp(() {
      game = SkyscrapersGame(size: 4);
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

    test('selectCell updates selection', () {
      game.start();
      game.selectCell(1, 2);
      final state = game.state as dynamic;
      expect(state.selectedRow, 1);
      expect(state.selectedCol, 2);
    });

    test('placeNumber updates userGrid', () {
      game.start();
      final state = game.state as dynamic;
      int row = -1, col = -1;
      for (var y = 0; y < state.size; y++) {
        for (var x = 0; x < state.size; x++) {
          if (!state.givenCells[y][x]) {
            row = y;
            col = x;
            break;
          }
        }
        if (row >= 0) break;
      }
      game.placeNumber(row, col, 1);
      final updated = game.state as dynamic;
      expect(updated.userGrid[row][col], 1);
    });

    test('eraseCell clears cell', () {
      game.start();
      final state = game.state as dynamic;
      int row = -1, col = -1;
      for (var y = 0; y < state.size; y++) {
        for (var x = 0; x < state.size; x++) {
          if (!state.givenCells[y][x]) {
            row = y;
            col = x;
            break;
          }
        }
        if (row >= 0) break;
      }
      game.placeNumber(row, col, 1);
      game.eraseCell(row, col);
      final updated = game.state as dynamic;
      expect(updated.userGrid[row][col], isNull);
    });

    test('cannot modify given cell', () {
      game.start();
      final state = game.state as dynamic;
      int row = -1, col = -1;
      for (var y = 0; y < state.size; y++) {
        for (var x = 0; x < state.size; x++) {
          if (state.givenCells[y][x]) {
            row = y;
            col = x;
            break;
          }
        }
        if (row >= 0) break;
      }
      final original = state.userGrid[row][col];
      game.placeNumber(row, col, 99);
      final updated = game.state as dynamic;
      expect(updated.userGrid[row][col], original);
    });

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = SkyscrapersGame(size: 4);
      newGame.init();
      await newGame.load(save);
      final loadedState = newGame.state as dynamic;
      expect(loadedState.score, save.data['score']);
      newGame.dispose();
    });
  });

  group('SkyscrapersGame sizes', () {
    test('5x5 game works', () {
      final game = SkyscrapersGame(size: 5);
      game.start();
      final state = game.state as dynamic;
      expect(state.size, 5);
      expect(state.topClues.length, 5);
      expect(state.solution.length, 5);
      game.dispose();
    });

    test('6x6 game works', () {
      final game = SkyscrapersGame(size: 6);
      game.start();
      final state = game.state as dynamic;
      expect(state.size, 6);
      expect(state.solution.length, 6);
      game.dispose();
    });
  });
}
