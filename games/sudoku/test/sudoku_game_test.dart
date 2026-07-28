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
}
