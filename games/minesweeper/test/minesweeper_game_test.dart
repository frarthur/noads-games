import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_minesweeper/src/minesweeper_game.dart';
import 'package:game_minesweeper/src/minesweeper_generator.dart';

void main() {
  group('MinesweeperGenerator', () {
    test('generates correct number of mines', () {
      final gen = MinesweeperGenerator();
      final mines = gen.generateMines(rows: 8, cols: 8, mineCount: 10);
      final count = mines.fold<int>(
        0,
        (sum, row) => sum + row.where((m) => m).length,
      );
      expect(count, 10);
    });

    test('safe cell has no mine', () {
      final gen = MinesweeperGenerator();
      final mines = gen.generateMines(
        rows: 8,
        cols: 8,
        mineCount: 10,
        safeRow: 3,
        safeCol: 3,
      );
      expect(mines[3][3], isFalse);
    });

    test('adjacent counts are correct', () {
      final gen = MinesweeperGenerator();
      final mines = gen.generateMines(rows: 3, cols: 3, mineCount: 0);
      mines[0][0] = true;
      final counts = gen.computeAdjacentCounts(mines, rows: 3, cols: 3);
      expect(counts[1][1], 1);
      expect(counts[0][1], 1);
      expect(counts[2][2], 0);
    });
  });

  group('MinesweeperGame', () {
    late MinesweeperGame game;

    setUp(() {
      game = MinesweeperGame(rows: 8, cols: 8, mineCount: 5);
    });

    tearDown(() {
      game.dispose();
    });

    test('start sets playing state', () {
      game.start();
      expect(game.state.status, GameStatus.playing);
    });

    test('pause and resume', () {
      game.start();
      game.pause();
      expect(game.state.status, GameStatus.paused);
      game.resume();
      expect(game.state.status, GameStatus.playing);
    });

    test('toggle flag increases flag count', () {
      game.start();
      game.toggleFlagMode();
      game.tapCell(0, 0);
      expect(game.state.remainingMines, 4);
      game.tapCell(0, 0);
      expect(game.state.remainingMines, 5);
    });

    test('save and load', () async {
      game.start();
      game.toggleFlagMode();
      game.tapCell(0, 0);
      game.toggleFlagMode();
      game.tapCell(1, 1);
      final save = await game.save();
      final newGame = MinesweeperGame(rows: 8, cols: 8, mineCount: 5);
      newGame.init();
      await newGame.load(save);
      expect(newGame.state.remainingMines, 4);
      newGame.dispose();
    });
  });
}
