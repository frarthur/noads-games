import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_hitori/src/hitori_game.dart';
import 'package:game_hitori/src/hitori_generator.dart';

void main() {
  group('HitoriGenerator', () {
    test('generates valid puzzle grid', () {
      final generator = HitoriGenerator();
      final puzzle = generator.generatePuzzle(5);
      expect(puzzle.length, 5);
      for (final row in puzzle) {
        expect(row.length, 5);
        for (final num in row) {
          expect(num, greaterThan(0));
          expect(num, lessThanOrEqualTo(5));
        }
      }
    });

    test('generates different grids on multiple calls', () {
      final generator = HitoriGenerator();
      final g1 = generator.generatePuzzle(5);
      final g2 = generator.generatePuzzle(5);
      var different = false;
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          if (g1[r][c] != g2[r][c]) {
            different = true;
            break;
          }
        }
      }
      expect(different, isTrue);
    });
  });

  group('HitoriGame', () {
    late HitoriGame game;

    setUp(() {
      game = HitoriGame(size: 5);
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

    test('start generates puzzle with correct size', () {
      game.start();
      expect(game.state.puzzle.length, 5);
      for (final row in game.state.puzzle) {
        expect(row.length, 5);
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

    test('tapCell toggles shading', () {
      game.start();
      expect(game.state.shaded[0][0], isFalse);
      game.tapCell(0, 0);
      expect(game.state.shaded[0][0], isTrue);
      game.tapCell(0, 0);
      expect(game.state.shaded[0][0], isFalse);
    });

    test('tapCell prevents adjacent shading', () {
      game.start();
      game.tapCell(0, 0);
      expect(game.state.shaded[0][0], isTrue);
      game.tapCell(0, 1);
      expect(game.state.shaded[0][1], isFalse);
    });

    test('tapCell allows diagonal shading', () {
      game.start();
      game.tapCell(0, 0);
      expect(game.state.shaded[0][0], isTrue);
      game.tapCell(1, 1);
      expect(game.state.shaded[1][1], isTrue);
    });

    test('save and load preserves puzzle and shadings', () async {
      game.start();
      game.tapCell(2, 2);
      game.tapCell(0, 4);
      final save = await game.save();
      final newGame = HitoriGame(size: 5);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.shaded[2][2], isTrue);
      expect(newGame.state.shaded[0][4], isTrue);
      expect(newGame.state.shaded[0][0], isFalse);
      expect(newGame.state.score, save.data['score']);
      newGame.dispose();
    });

    test('save and load preserves puzzle numbers', () async {
      game.start();
      final originalPuzzle = game.state.puzzle
          .map((r) => List<int>.from(r))
          .toList();
      final save = await game.save();
      final newGame = HitoriGame(size: 5);
      newGame.init();
      await newGame.load(save);
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          expect(newGame.state.puzzle[r][c], originalPuzzle[r][c]);
        }
      }
      newGame.dispose();
    });

    test('game not won on start with duplicates', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('unshading restores original state', () {
      game.start();
      game.tapCell(0, 0);
      expect(game.state.shaded[0][0], isTrue);
      game.tapCell(0, 0);
      expect(game.state.shaded[0][0], isFalse);
      game.tapCell(0, 0);
      expect(game.state.shaded[0][0], isTrue);
    });

    test('tapCell respects boundary indices', () {
      game.start();
      game.tapCell(0, 0);
      expect(game.state.shaded[0][0], isTrue);
      game.tapCell(4, 4);
      expect(game.state.shaded[4][4], isTrue);
      game.tapCell(0, 4);
      expect(game.state.shaded[0][4], isTrue);
      game.tapCell(4, 0);
      expect(game.state.shaded[4][0], isTrue);
    });
  });
}
