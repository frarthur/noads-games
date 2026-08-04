import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_kakuro/src/kakuro_game.dart';
import 'package:game_kakuro/src/kakuro_generator.dart';
import 'package:game_kakuro/src/kakuro_state.dart';

void main() {
  group('KakuroGenerator', () {
    test('generates puzzle with correct dimensions', () {
      final generator = KakuroGenerator();
      final puzzle = generator.generatePuzzle(4, 4);
      expect(puzzle.cells.length, 4);
      for (final row in puzzle.cells) {
        expect(row.length, greaterThan(0));
      }
    });

    test('puzzle has clue cells', () {
      final generator = KakuroGenerator();
      final puzzle = generator.generatePuzzle(4, 4);
      var clueCount = 0;
      for (final row in puzzle.cells) {
        for (final cell in row) {
          if (cell.type == KakuroCellType.clue) clueCount++;
        }
      }
      expect(clueCount, greaterThan(0));
    });

    test('puzzle has input cells', () {
      final generator = KakuroGenerator();
      final puzzle = generator.generatePuzzle(4, 4);
      var inputCount = 0;
      for (final row in puzzle.cells) {
        for (final cell in row) {
          if (cell.type == KakuroCellType.input) inputCount++;
        }
      }
      expect(inputCount, greaterThan(0));
    });
  });

  group('KakuroGame', () {
    late KakuroGame game;

    setUp(() {
      game = KakuroGame(rows: 4, cols: 4);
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

    test('start generates cells', () {
      game.start();
      expect(game.state.cells.length, 4);
    });

    test('selectCell selects input cell', () {
      game.start();
      for (var r = 0; r < game.state.cells.length; r++) {
        for (var c = 0; c < game.state.cells[r].length; c++) {
          if (game.state.cells[r][c].type == KakuroCellType.input &&
              !game.state.cells[r][c].given) {
            game.selectCell(r, c);
            expect(game.selectedRow, r);
            expect(game.selectedCol, c);
            return;
          }
        }
      }
    });

    test('selectCell ignores clue cells', () {
      game.start();
      for (var r = 0; r < game.state.cells.length; r++) {
        for (var c = 0; c < game.state.cells[r].length; c++) {
          if (game.state.cells[r][c].type == KakuroCellType.clue) {
            game.selectCell(r, c);
            expect(game.selectedRow, isNull);
            expect(game.selectedCol, isNull);
            return;
          }
        }
      }
    });

    test('inputNumber sets value', () {
      game.start();
      for (var r = 0; r < game.state.cells.length; r++) {
        for (var c = 0; c < game.state.cells[r].length; c++) {
          if (game.state.cells[r][c].type == KakuroCellType.input &&
              !game.state.cells[r][c].given) {
            game.selectCell(r, c);
            game.inputNumber(5);
            for (var rr = 0; rr < game.state.cells.length; rr++) {
              for (var cc = 0; cc < game.state.cells[rr].length; cc++) {
                if (rr == r && cc == c) {
                  expect(game.state.cells[rr][cc].value, 5);
                }
              }
            }
            return;
          }
        }
      }
    });

    test('inputNumber toggles off same number', () {
      game.start();
      for (var r = 0; r < game.state.cells.length; r++) {
        for (var c = 0; c < game.state.cells[r].length; c++) {
          if (game.state.cells[r][c].type == KakuroCellType.input &&
              !game.state.cells[r][c].given) {
            game.selectCell(r, c);
            game.inputNumber(7);
            expect(game.state.cells[r][c].value, 7);
            game.inputNumber(7);
            expect(game.state.cells[r][c].value, 0);
            return;
          }
        }
      }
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

    test('save and load preserves cells', () async {
      game.start();
      for (var r = 0; r < game.state.cells.length; r++) {
        for (var c = 0; c < game.state.cells[r].length; c++) {
          if (game.state.cells[r][c].type == KakuroCellType.input &&
              !game.state.cells[r][c].given) {
            game.selectCell(r, c);
            game.inputNumber(1);
            break;
          }
        }
      }
      final save = await game.save();
      final newGame = KakuroGame(rows: 4, cols: 4);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.rows, game.state.rows);
      expect(newGame.state.cells.length, game.state.cells.length);
      newGame.dispose();
    });
  });
}
