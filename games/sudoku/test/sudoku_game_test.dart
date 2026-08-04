import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_sudoku/src/sudoku_game.dart';
import 'package:game_sudoku/src/sudoku_generator.dart';

void main() {
  group('SudokuGenerator', () {
    test('generates valid solution', () {
      final generator = SudokuGenerator();
      final solution = generator.generateSolution();
      expect(solution.length, 9);
      for (final row in solution) {
        expect(row.length, 9);
        expect(row.toSet().length, 9);
      }
    });
  });

  group('SudokuGame', () {
    late SudokuGame game;

    setUp(() {
      game = SudokuGame(cluesToRemove: 40);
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

    test('save and load', () async {
      game.start();
      final save = await game.save();
      final newGame = SudokuGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.score, save.data['score']);
      newGame.dispose();
    });
  });

  group('Notes mode', () {
    late SudokuGame game;
    late int row;
    late int col;

    setUp(() {
      game = SudokuGame(cluesToRemove: 40);
      game.init();
      game.start();
      for (var y = 0; y < 9; y++) {
        for (var x = 0; x < 9; x++) {
          if (!game.state.givenCells[y][x]) {
            row = y;
            col = x;
            break;
          }
        }
        if (!game.state.givenCells[row][col]) break;
      }
    });

    tearDown(() {
      game.dispose();
    });

    test('togglePencilMode toggles pencilMode', () {
      expect(game.state.pencilMode, isFalse);
      game.togglePencilMode();
      expect(game.state.pencilMode, isTrue);
      game.togglePencilMode();
      expect(game.state.pencilMode, isFalse);
    });

    test('toggleNote adds and removes notes', () {
      game.toggleNote(row, col, 5);
      expect(game.state.notes[row][col], contains(5));
      game.toggleNote(row, col, 5);
      expect(game.state.notes[row][col], isNot(contains(5)));
    });

    test('toggleNote is ignored on given cells', () {
      int givenRow = -1;
      int givenCol = -1;
      for (var y = 0; y < 9; y++) {
        for (var x = 0; x < 9; x++) {
          if (game.state.givenCells[y][x]) {
            givenRow = y;
            givenCol = x;
            break;
          }
        }
        if (givenRow >= 0) break;
      }
      game.toggleNote(givenRow, givenCol, 5);
      expect(game.state.notes[givenRow][givenCol], isEmpty);
    });

    test('placeNumber clears the same number in row, column and box', () {
      final value = game.state.solution[row][col];
      game.toggleNote(row, col, value);
      game.toggleNote(row, (col + 1) % 9, value);
      game.placeNumber(row, col, value);
      expect(game.state.notes[row][col], isEmpty);
      expect(game.state.notes[row][(col + 1) % 9], isNot(contains(value)));
    });

    test('eraseCell in pencil mode clears notes only', () {
      game.togglePencilMode();
      game.toggleNote(row, col, 5);
      game.toggleNote(row, col, 6);
      game.eraseCell(row, col);
      expect(game.state.notes[row][col], isEmpty);
      expect(game.state.userGrid[row][col], isNull);
    });

    test('save and load preserves notes', () async {
      game.togglePencilMode();
      game.toggleNote(row, col, 3);
      game.toggleNote(row, col, 7);
      final save = await game.save();
      final newGame = SudokuGame();
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.notes[row][col], {3, 7});
      expect(newGame.state.pencilMode, isTrue);
      newGame.dispose();
    });
  });
}
