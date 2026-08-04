import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_hashi/src/hashi_game.dart';
import 'package:game_hashi/src/hashi_generator.dart';

void main() {
  group('HashiGenerator', () {
    test('generates puzzle with correct dimensions', () {
      final generator = HashiGenerator();
      final grid = generator.generatePuzzle(6, 6, 3);
      expect(grid.values.length, 6);
      for (final row in grid.values) {
        expect(row.length, 6);
      }
    });

    test('generates puzzle with islands', () {
      final generator = HashiGenerator();
      final grid = generator.generatePuzzle(6, 6, 3);
      var islandCount = 0;
      for (var r = 0; r < 6; r++) {
        for (var c = 0; c < 6; c++) {
          if (grid.values[r][c] > 0) islandCount++;
        }
      }
      expect(islandCount, greaterThan(0));
    });

    test('island values are positive', () {
      final generator = HashiGenerator();
      final grid = generator.generatePuzzle(6, 6, 3);
      for (var r = 0; r < 6; r++) {
        for (var c = 0; c < 6; c++) {
          if (grid.values[r][c] > 0) {
            expect(grid.values[r][c], greaterThan(0));
            expect(grid.values[r][c], lessThanOrEqualTo(8));
          }
        }
      }
    });
  });

  group('HashiGame', () {
    late HashiGame game;

    setUp(() {
      game = HashiGame(rows: 6, cols: 6, islandCount: 3);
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

    test('start generates grid with correct dimensions', () {
      game.start();
      expect(game.state.values.length, 6);
      for (final row in game.state.values) {
        expect(row.length, 6);
      }
    });

    test('start resets bridges', () {
      game.start();
      for (var r = 0; r < 6; r++) {
        for (var c = 0; c < 6; c++) {
          expect(game.state.horizontalBridges[r][c], 0);
          expect(game.state.verticalBridges[r][c], 0);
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

    test('onDragStart sets drag internally', () {
      game.start();
      game.onDragStart(const Offset(100, 100));
    });

    test('save and load preserves values', () async {
      game.start();
      final save = await game.save();
      final newGame = HashiGame(rows: 6, cols: 6, islandCount: 3);
      newGame.init();
      await newGame.load(save);
      for (var r = 0; r < 6; r++) {
        for (var c = 0; c < 6; c++) {
          expect(newGame.state.values[r][c], game.state.values[r][c]);
        }
      }
      newGame.dispose();
    });

    test('init resets accumulated time', () {
      game.init();
      expect(game.state.elapsedTime, Duration.zero);
    });
  });
}
